-- =============================================================================
-- Project 04: Banking and Transaction Management - Hardened ACID Procedures
-- Target: MySQL 8.0.44+ (InnoDB)
-- Educational Demonstration Note: Illustrates transaction locking, explicit
-- MySQL NOT FOUND (SQLSTATE '02000') handling on SELECT ... INTO, double-entry
-- transfer ledger recording, and SQLEXCEPTION rollback/RESIGNAL handlers in
-- MySQL 8.0. Consistent ascending lock ordering reduces AB/BA deadlock risk
-- across concurrent transfers, though it does not eliminate every possible
-- database deadlock scenario. This project is an educational demonstration,
-- not production financial software.
-- =============================================================================

USE proj04_banking_ledger;

DROP PROCEDURE IF EXISTS sp_execute_verified_merchant_debit;
DROP PROCEDURE IF EXISTS sp_transfer_between_accounts;

-- noqa: disable=PRS,LXR
DELIMITER $$

-- =============================================================================
-- 1. Hardened Merchant Debit Procedure with Explicit NOT FOUND & SQLEXCEPTION Handlers
-- =============================================================================
CREATE PROCEDURE sp_execute_verified_merchant_debit(
    IN  p_transaction_id INT,
    IN  p_customer_id INT,
    IN  p_account_id INT,
    IN  p_merchant_id INT,
    IN  p_amount DECIMAL(10, 2),
    OUT p_result_code VARCHAR(40),
    OUT p_result_message VARCHAR(120)
)
proc_main: BEGIN
    DECLARE v_owner_customer_id INT DEFAULT NULL;
    DECLARE v_current_balance DECIMAL(10, 2) DEFAULT NULL;
    DECLARE v_kyc_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_merchant_exists INT DEFAULT 0;
    DECLARE v_existing_txn_id INT DEFAULT NULL;
    DECLARE v_not_found INT DEFAULT 0;

    -- Prevent zero-row SELECT ... INTO from raising an unhandled Warning 1329 / NOT FOUND
    DECLARE CONTINUE HANDLER FOR NOT FOUND
    BEGIN
        SET v_not_found = 1;
    END;

    -- Rollback and propagate on any unexpected SQL exception
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Gate 1: Validate strictly positive transaction amount and positive IDs
    IF p_transaction_id IS NULL OR p_transaction_id <= 0
       OR p_customer_id IS NULL OR p_customer_id <= 0
       OR p_account_id IS NULL OR p_account_id <= 0
       OR p_merchant_id IS NULL OR p_merchant_id <= 0 THEN
        SET p_result_code = 'ERR_INVALID_ACCOUNT';
        SET p_result_message = 'Transaction, customer, account, and merchant IDs must be positive integers';
        LEAVE proc_main;
    END IF;

    IF p_amount IS NULL OR p_amount <= 0.00 THEN
        SET p_result_code = 'ERR_INVALID_AMOUNT';
        SET p_result_message = 'Transaction amount must be strictly greater than zero';
        LEAVE proc_main;
    END IF;

    START TRANSACTION;

    -- Gate 2: Lock and check the unique transaction key without an aggregate locking read.
    -- A missing-key SELECT ... FOR UPDATE sets v_not_found through the explicit handler.
    SET v_not_found = 0;
    SET v_existing_txn_id = NULL;
    SELECT transaction_id INTO v_existing_txn_id
    FROM transactions
    WHERE transaction_id = p_transaction_id
    FOR UPDATE;

    IF v_not_found = 0 AND v_existing_txn_id IS NOT NULL THEN
        ROLLBACK;
        SET p_result_code = 'ERR_DUPLICATE_TXN_ID';
        SET p_result_message = 'Duplicate transaction_id rejected';
        LEAVE proc_main;
    END IF;

    -- Gate 3: Verify merchant reference exists in reconciled merchants table
    SELECT COUNT(*) INTO v_merchant_exists
    FROM merchants
    WHERE merchant_id = p_merchant_id;

    IF v_merchant_exists = 0 THEN
        ROLLBACK;
        SET p_result_code = 'ERR_INVALID_MERCHANT';
        SET p_result_message = 'Referenced merchant_id is not registered';
        LEAVE proc_main;
    END IF;

    -- Gate 4 & 5: Lock account and owner customer row with SELECT ... FOR UPDATE
    -- Reset v_not_found before SELECT ... INTO that can return zero rows
    SET v_not_found = 0;
    SELECT a.customer_id, a.balance, c.kyc_status
    INTO v_owner_customer_id, v_current_balance, v_kyc_status
    FROM accounts a
    INNER JOIN customer c ON a.customer_id = c.customer_id
    WHERE a.account_id = p_account_id
    FOR UPDATE;

    IF v_not_found = 1 OR v_owner_customer_id IS NULL THEN
        ROLLBACK;
        SET p_result_code = 'ERR_INVALID_ACCOUNT';
        SET p_result_message = 'Referenced account_id does not exist';
        LEAVE proc_main;
    END IF;

    -- Gate 6: Verify account ownership and authorization
    IF v_owner_customer_id <> p_customer_id THEN
        ROLLBACK;
        SET p_result_code = 'ERR_UNAUTHORIZED_OWNER';
        SET p_result_message = 'Customer does not own the specified account_id';
        LEAVE proc_main;
    END IF;

    -- Gate 7: Verify customer KYC status is 'Verified'
    IF v_kyc_status <> 'Verified' THEN
        ROLLBACK;
        SET p_result_code = 'ERR_KYC_NOT_VERIFIED';
        SET p_result_message = 'Debit rejected because customer KYC status is not Verified';
        LEAVE proc_main;
    END IF;

    -- Gate 8: Verify sufficient account balance
    IF v_current_balance < p_amount THEN
        INSERT INTO transactions (
            transaction_id, account_id, merchant_id, amount,
            transaction_type, payment_status, transaction_date
        ) VALUES (
            p_transaction_id, p_account_id, p_merchant_id, p_amount,
            'Debit', 'Failed', CURDATE()
        );
        COMMIT;
        SET p_result_code = 'FAILED_INSUFFICIENT_FUNDS';
        SET p_result_message = 'Insufficient funds: logged as Failed transaction without balance debit';
        LEAVE proc_main;
    END IF;

    -- Gate 9: Execute atomic debit and ledger insert
    UPDATE accounts
    SET balance = balance - p_amount
    WHERE account_id = p_account_id;

    INSERT INTO transactions (
        transaction_id, account_id, merchant_id, amount,
        transaction_type, payment_status, transaction_date
    ) VALUES (
        p_transaction_id, p_account_id, p_merchant_id, p_amount,
        'Debit', 'Success', CURDATE()
    );

    COMMIT;
    SET p_result_code = 'SUCCESS';
    SET p_result_message = 'Debit settled and account balance updated atomically';
END$$

-- =============================================================================
-- 2. Account-to-Account Transfer Procedure with Complete Endpoint Verification,
--    Explicit NOT FOUND Handler, Canonical Ascending Lock Ordering & Double-Entry Ledger
-- =============================================================================
CREATE PROCEDURE sp_transfer_between_accounts(
    IN  p_transfer_id INT,
    IN  p_initiating_customer_id INT,
    IN  p_from_account_id INT,
    IN  p_to_account_id INT,
    IN  p_amount DECIMAL(10, 2),
    OUT p_result_code VARCHAR(40),
    OUT p_result_message VARCHAR(120)
)
transfer_main: BEGIN
    DECLARE v_first_lock INT DEFAULT NULL;
    DECLARE v_second_lock INT DEFAULT NULL;
    DECLARE v_locked_account_id INT DEFAULT NULL;
    DECLARE v_existing_transfer_id INT DEFAULT NULL;
    DECLARE v_not_found INT DEFAULT 0;

    DECLARE v_from_owner_id INT DEFAULT NULL;
    DECLARE v_from_balance DECIMAL(10, 2) DEFAULT NULL;
    DECLARE v_from_kyc VARCHAR(20) DEFAULT NULL;

    DECLARE v_to_owner_id INT DEFAULT NULL;
    DECLARE v_to_balance DECIMAL(10, 2) DEFAULT NULL;
    DECLARE v_to_kyc VARCHAR(20) DEFAULT NULL;

    DECLARE v_new_from_balance DECIMAL(10, 2) DEFAULT NULL;
    DECLARE v_new_to_balance DECIMAL(10, 2) DEFAULT NULL;

    -- Explicitly catch MySQL NOT FOUND (SQLSTATE '02000', Error 1329) when any
    -- non-aggregated SELECT ... INTO returns zero rows (e.g., missing source or destination account)
    DECLARE CONTINUE HANDLER FOR NOT FOUND
    BEGIN
        SET v_not_found = 1;
    END;

    -- Rollback all partial changes and propagate on any unexpected SQL exception
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Requirement 1: Validate transfer_id, customer_id, and both account IDs are non-null positive integers
    IF p_transfer_id IS NULL OR p_transfer_id <= 0
       OR p_initiating_customer_id IS NULL OR p_initiating_customer_id <= 0
       OR p_from_account_id IS NULL OR p_from_account_id <= 0
       OR p_to_account_id IS NULL OR p_to_account_id <= 0 THEN
        SET p_result_code = 'ERR_INVALID_ACCOUNT_ID';
        SET p_result_message = 'Transfer ID, customer ID, and both account IDs must be positive integers';
        LEAVE transfer_main;
    END IF;

    -- Requirement 2: Reject identical source and destination accounts
    IF p_from_account_id = p_to_account_id THEN
        SET p_result_code = 'ERR_SAME_ACCOUNT';
        SET p_result_message = 'Source and destination accounts cannot be identical';
        LEAVE transfer_main;
    END IF;

    -- Requirement 3: Validate strictly positive transfer amount
    IF p_amount IS NULL OR p_amount <= 0.00 THEN
        SET p_result_code = 'ERR_INVALID_AMOUNT';
        SET p_result_message = 'Transfer amount must be strictly greater than zero';
        LEAVE transfer_main;
    END IF;

    SET v_first_lock  = LEAST(p_from_account_id, p_to_account_id);
    SET v_second_lock = GREATEST(p_from_account_id, p_to_account_id);

    START TRANSACTION;

    -- Requirement 16: Lock and check the unique transfer key without an aggregate locking read.
    -- The primary-key lookup also protects the missing-key range under InnoDB REPEATABLE READ;
    -- the unique key remains the final concurrency-safe duplicate safeguard.
    SET v_not_found = 0;
    SET v_existing_transfer_id = NULL;
    SELECT transfer_id INTO v_existing_transfer_id
    FROM account_transfers
    WHERE transfer_id = p_transfer_id
    FOR UPDATE;

    IF v_not_found = 0 AND v_existing_transfer_id IS NOT NULL THEN
        ROLLBACK;
        SET p_result_code = 'ERR_DUPLICATE_TRANSFER_ID';
        SET p_result_message = 'Duplicate transfer_id rejected to prevent double transfer';
        LEAVE transfer_main;
    END IF;

    -- Requirements 9 & 10: Lock each primary-key row in canonical ascending account_id order.
    -- Use direct SELECT ... INTO locking reads (not aggregate COUNT(*) reads), and explicitly
    -- handle missing rows so the lock probes cannot escape as an unhandled SQLSTATE '02000'.
    -- Canonical ordering reduces AB/BA circular lock-wait risk; it does not eliminate every deadlock.
    SET v_not_found = 0;
    SET v_locked_account_id = NULL;
    SELECT account_id INTO v_locked_account_id
    FROM accounts
    WHERE account_id = v_first_lock
    FOR UPDATE;

    IF v_not_found = 1 OR v_locked_account_id IS NULL THEN
        ROLLBACK;
        IF v_first_lock = p_from_account_id THEN
            SET p_result_code = 'ERR_SOURCE_ACCOUNT_NOT_FOUND';
            SET p_result_message = 'Source account_id does not exist';
        ELSE
            SET p_result_code = 'ERR_DEST_ACCOUNT_NOT_FOUND';
            SET p_result_message = 'Destination account_id does not exist';
        END IF;
        LEAVE transfer_main;
    END IF;

    SET v_not_found = 0;
    SET v_locked_account_id = NULL;
    SELECT account_id INTO v_locked_account_id
    FROM accounts
    WHERE account_id = v_second_lock
    FOR UPDATE;

    IF v_not_found = 1 OR v_locked_account_id IS NULL THEN
        ROLLBACK;
        IF v_second_lock = p_from_account_id THEN
            SET p_result_code = 'ERR_SOURCE_ACCOUNT_NOT_FOUND';
            SET p_result_message = 'Source account_id does not exist';
        ELSE
            SET p_result_code = 'ERR_DEST_ACCOUNT_NOT_FOUND';
            SET p_result_message = 'Destination account_id does not exist';
        END IF;
        LEAVE transfer_main;
    END IF;

    -- Requirement 4 (Source): Inspect locked source account and its owner KYC status
    SET v_not_found = 0;
    SELECT a.customer_id, a.balance, c.kyc_status
    INTO v_from_owner_id, v_from_balance, v_from_kyc
    FROM accounts a
    INNER JOIN customer c ON a.customer_id = c.customer_id
    WHERE a.account_id = p_from_account_id
    FOR UPDATE;

    IF v_not_found = 1 OR v_from_owner_id IS NULL THEN
        ROLLBACK;
        SET p_result_code = 'ERR_SOURCE_ACCOUNT_NOT_FOUND';
        SET p_result_message = 'Source account_id does not exist';
        LEAVE transfer_main;
    END IF;

    -- Requirement 4 (Destination): Inspect locked destination account and its owner KYC status
    SET v_not_found = 0;
    SELECT a.customer_id, a.balance, c.kyc_status
    INTO v_to_owner_id, v_to_balance, v_to_kyc
    FROM accounts a
    INNER JOIN customer c ON a.customer_id = c.customer_id
    WHERE a.account_id = p_to_account_id
    FOR UPDATE;

    IF v_not_found = 1 OR v_to_owner_id IS NULL THEN
        ROLLBACK;
        SET p_result_code = 'ERR_DEST_ACCOUNT_NOT_FOUND';
        SET p_result_message = 'Destination account_id does not exist';
        LEAVE transfer_main;
    END IF;

    -- Requirement 7: Enforce ownership and authorization rules on source account
    IF v_from_owner_id <> p_initiating_customer_id THEN
        ROLLBACK;
        SET p_result_code = 'ERR_UNAUTHORIZED_TRANSFER';
        SET p_result_message = 'Initiating customer does not own the source account';
        LEAVE transfer_main;
    END IF;

    -- Requirement 5: Verify source account is eligible for outbound transfers (Verified KYC)
    IF v_from_kyc <> 'Verified' THEN
        ROLLBACK;
        SET p_result_code = 'ERR_SOURCE_INELIGIBLE_KYC';
        SET p_result_message = 'Source account owner KYC status must be Verified to send transfers';
        LEAVE transfer_main;
    END IF;

    -- Requirement 6: Verify destination account is eligible to receive transfers (Verified KYC)
    IF v_to_kyc <> 'Verified' THEN
        ROLLBACK;
        SET p_result_code = 'ERR_DEST_INELIGIBLE_KYC';
        SET p_result_message = 'Destination account owner KYC status must be Verified to receive transfers';
        LEAVE transfer_main;
    END IF;

    -- Requirement 8: Verify sufficient source balance
    IF v_from_balance < p_amount THEN
        ROLLBACK;
        SET p_result_code = 'ERR_INSUFFICIENT_BALANCE';
        SET p_result_message = 'Source account has insufficient funds for the requested transfer';
        LEAVE transfer_main;
    END IF;

    -- Requirements 11 & 15: Perform debit and credit atomically and verify affected row counts
    UPDATE accounts
    SET balance = balance - p_amount
    WHERE account_id = p_from_account_id;

    IF ROW_COUNT() <> 1 THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Atomic transfer abort: source account debit did not affect exactly 1 row';
    END IF;

    UPDATE accounts
    SET balance = balance + p_amount
    WHERE account_id = p_to_account_id;

    IF ROW_COUNT() <> 1 THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Atomic transfer abort: destination account credit did not affect exactly 1 row';
    END IF;

    SET v_new_from_balance = v_from_balance - p_amount;
    SET v_new_to_balance   = v_to_balance + p_amount;

    -- Requirements 12 & 13: Record transfer header and paired Debit & Credit ledger entries
    INSERT INTO account_transfers (
        transfer_id, initiating_customer_id, from_account_id, to_account_id,
        amount, transfer_status, transfer_date
    ) VALUES (
        p_transfer_id, p_initiating_customer_id, p_from_account_id, p_to_account_id,
        p_amount, 'Success', CURDATE()
    );

    -- Outbound Debit Leg referencing transfer_id, source account, and destination counterparty
    INSERT INTO transfer_ledger_entries (
        transfer_id, account_id, counterparty_account_id,
        entry_type, amount, balance_after, entry_date
    ) VALUES (
        p_transfer_id, p_from_account_id, p_to_account_id,
        'Debit', p_amount, v_new_from_balance, CURDATE()
    );

    -- Inbound Credit Leg referencing transfer_id, destination account, and source counterparty
    INSERT INTO transfer_ledger_entries (
        transfer_id, account_id, counterparty_account_id,
        entry_type, amount, balance_after, entry_date
    ) VALUES (
        p_transfer_id, p_to_account_id, p_from_account_id,
        'Credit', p_amount, v_new_to_balance, CURDATE()
    );

    COMMIT;
    SET p_result_code = 'SUCCESS_TRANSFER';
    SET p_result_message = 'Atomic transfer committed with paired debit and credit ledger entries';
END$$

DELIMITER ;
-- noqa: enable=PRS,LXR
