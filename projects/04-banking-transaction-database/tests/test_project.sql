-- =============================================================================
-- Project 04: Comprehensive Functional & Behavioral Test Suite (24 Assertions)
-- P04_T01 - P04_T10: Ledger volumes, orphan merchant 204 detection, reconciled
--                    FK integrity, KYC compliance audits, and merchant debit gates.
-- P04_T11 - P04_T24: Complete functional test suite for sp_transfer_between_accounts
--                    covering all 16 integrity rules, including genuine mid-procedure
--                    trigger failure injection and EXIT HANDLER rollback (P04_T21),
--                    invalid/zero IDs (P04_T22), ineligible source KYC (P04_T23),
--                    and NULL/zero transfer amount (P04_T24).
-- =============================================================================

USE proj04_banking_ledger;

-- P04_T01: Verify baseline settled debit volume equals Rs. 26,000.00 across 6 transactions
SELECT
    'P04_T01' AS test_id,
    '04-banking-transaction-database' AS project,
    'Verify settled debit volume equals 26000.00 across 6 Success transactions' AS description,
    '6|26000.00' AS expected_result,
    CONCAT(COUNT(*), '|', ROUND(SUM(amount), 2)) AS actual_result,
    CASE
        WHEN COUNT(*) = 6 AND ROUND(SUM(amount), 2) = 26000.00 THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM transactions
WHERE payment_status = 'Success';

-- P04_T02: Verify baseline failed debit volume equals Rs. 18,500.00 across 4 transactions
SELECT
    'P04_T02' AS test_id,
    '04-banking-transaction-database' AS project,
    'Verify failed debit volume equals 18500.00 across 4 Failed transactions' AS description,
    '4|18500.00' AS expected_result,
    CONCAT(COUNT(*), '|', ROUND(SUM(amount), 2)) AS actual_result,
    CASE
        WHEN COUNT(*) = 4 AND ROUND(SUM(amount), 2) = 18500.00 THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM transactions
WHERE payment_status = 'Failed';

-- P04_T03: Verify raw staging audit detects 2 orphan transactions for merchant_id = 204 (Rs. 4,500.00)
SELECT
    'P04_T03' AS test_id,
    '04-banking-transaction-database' AS project,
    'Verify raw staging audit detects 2 orphan transactions referencing merchant_id 204' AS description,
    '2|4500.00' AS expected_result,
    CONCAT(COUNT(*), '|', ROUND(SUM(tr.amount), 2)) AS actual_result,
    CASE
        WHEN COUNT(*) = 2 AND ROUND(SUM(tr.amount), 2) = 4500.00 THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM transactions_raw_staging AS tr
LEFT JOIN merchants_raw_staging AS mr
    ON tr.merchant_id = mr.merchant_id
WHERE mr.merchant_id IS NULL;

-- P04_T04: Verify reconciled production transactions table has 0 orphan merchants
SELECT
    'P04_T04' AS test_id,
    '04-banking-transaction-database' AS project,
    'Verify reconciled transactions table has zero orphan merchant references' AS description,
    '0' AS expected_result,
    CAST(COUNT(*) AS CHAR) AS actual_result,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM transactions AS t
LEFT JOIN merchants AS m
    ON t.merchant_id = m.merchant_id
WHERE m.merchant_id IS NULL;

-- P04_T05: Verify Pending-KYC settled debit exposure (Rs. 10,500.00 across accounts 105 and 108)
SELECT
    'P04_T05' AS test_id,
    '04-banking-transaction-database' AS project,
    'Verify Pending-KYC customers executed 10500.00 in historical settled debits' AS description,
    '10500.00' AS expected_result,
    CAST(ROUND(SUM(settled_debit_volume), 2) AS CHAR) AS actual_result,
    CASE
        WHEN ROUND(SUM(settled_debit_volume), 2) = 10500.00 THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM vw_customer_account_kyc_ledger
WHERE kyc_status = 'Pending';

-- P04_T06: Verify 2 registered customers have no bank account (customer_ids 9 and 10)
SELECT
    'P04_T06' AS test_id,
    '04-banking-transaction-database' AS project,
    'Verify 2 registered customers have not opened a bank account' AS description,
    '2' AS expected_result,
    CAST(COUNT(*) AS CHAR) AS actual_result,
    CASE
        WHEN COUNT(*) = 2 THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM vw_customer_account_kyc_ledger
WHERE account_id IS NULL;

-- P04_T07: Behavioral Test of sp_execute_verified_merchant_debit - Valid Verified Debit
CALL sp_execute_verified_merchant_debit(311, 1, 101, 201, 2000.00, @rc1, @rm1);
SELECT
    'P04_T07' AS test_id,
    '04-banking-transaction-database' AS project,
    'Behavioral test: sp_execute_verified_merchant_debit settles valid debit and reduces balance to 13000.00'
        AS description,
    'SUCCESS|13000.00' AS expected_result,
    CONCAT(@rc1, '|', ROUND(balance, 2)) AS actual_result,
    CASE
        WHEN @rc1 = 'SUCCESS' AND balance = 13000.00 THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM accounts
WHERE account_id = 101;
DELETE FROM transactions
WHERE transaction_id = 311;
UPDATE accounts
SET balance = 15000.00
WHERE account_id = 101;

-- P04_T08: Behavioral Test of sp_execute_verified_merchant_debit - Reject Pending KYC Customer
CALL sp_execute_verified_merchant_debit(312, 2, 102, 201, 500.00, @rc2, @rm2);
SELECT
    'P04_T08' AS test_id,
    '04-banking-transaction-database' AS project,
    'Behavioral test: sp_execute_verified_merchant_debit rejects Pending-KYC customer without changing balance'
        AS description,
    'ERR_KYC_NOT_VERIFIED|8000.00' AS expected_result,
    CONCAT(@rc2, '|', ROUND(balance, 2)) AS actual_result,
    CASE
        WHEN @rc2 = 'ERR_KYC_NOT_VERIFIED' AND balance = 8000.00 THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM accounts
WHERE account_id = 102;

-- P04_T09: Behavioral Test of sp_execute_verified_merchant_debit - Reject Unauthorized Account Owner
CALL sp_execute_verified_merchant_debit(313, 3, 101, 201, 500.00, @rc3, @rm3);
SELECT
    'P04_T09' AS test_id,
    '04-banking-transaction-database' AS project,
    'Behavioral test: sp_execute_verified_merchant_debit rejects unauthorized account owner' AS description,
    'ERR_UNAUTHORIZED_OWNER|15000.00' AS expected_result,
    CONCAT(@rc3, '|', ROUND(balance, 2)) AS actual_result,
    CASE
        WHEN @rc3 = 'ERR_UNAUTHORIZED_OWNER' AND balance = 15000.00 THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM accounts
WHERE account_id = 101;

-- P04_T10: Behavioral Test of sp_execute_verified_merchant_debit - Insufficient Funds Logging
CALL sp_execute_verified_merchant_debit(314, 6, 106, 201, 5000.00, @rc4, @rm4);
SELECT
    'P04_T10' AS test_id,
    '04-banking-transaction-database' AS project,
    CONCAT(
        'Behavioral test: sp_execute_verified_merchant_debit preserves 3000.00 balance',
        ' and logs Failed txn on insufficient funds'
    ) AS description,
    'FAILED_INSUFFICIENT_FUNDS|3000.00|Failed' AS expected_result,
    CONCAT(@rc4, '|', ROUND(a.balance, 2), '|', t.payment_status) AS actual_result,  -- noqa: RF02
    CASE
        WHEN
            @rc4 = 'FAILED_INSUFFICIENT_FUNDS'  -- noqa: RF02
            AND a.balance = 3000.00
            AND t.payment_status = 'Failed'
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM accounts AS a
INNER JOIN transactions AS t
    ON a.account_id = t.account_id
WHERE
    a.account_id = 106
    AND t.transaction_id = 314;
DELETE FROM transactions
WHERE transaction_id = 314;

-- =============================================================================
-- DEDICATED FUNCTIONAL TRANSFER INTEGRITY TESTS (P04_T11 - P04_T24)
-- =============================================================================

-- P04_T11: Successful Transfer & Exact Debit/Credit Account Balances
CALL sp_transfer_between_accounts(501, 1, 101, 103, 2500.00, @tr_code1, @tr_msg1);
SELECT
    'P04_T11' AS test_id,
    '04-banking-transaction-database' AS project,
    'Transfer test: successful transfer updates source (12500.00) and destination (22500.00) balances atomically'
        AS description,
    'SUCCESS_TRANSFER|12500.00|22500.00' AS expected_result,
    CONCAT(
        @tr_code1, '|',
        (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 101), '|',
        (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 103)
    ) AS actual_result,
    CASE
        WHEN
            @tr_code1 = 'SUCCESS_TRANSFER'
            AND (SELECT balance FROM accounts WHERE account_id = 101) = 12500.00
            AND (SELECT balance FROM accounts WHERE account_id = 103) = 22500.00
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status;

-- P04_T12: Verify Paired Double-Entry Transfer Ledger Entries (Debit & Credit Legs)
SELECT
    'P04_T12' AS test_id,
    '04-banking-transaction-database' AS project,
    'Transfer test: paired Debit and Credit ledger entries reference transfer 501 and accounts 101/103'
        AS description,
    '2|12500.00|22500.00' AS expected_result,
    CONCAT(
        COUNT(*), '|',
        MAX(
            CASE
                WHEN
                    account_id = 101
                    AND counterparty_account_id = 103
                    AND entry_type = 'Debit'
                    THEN ROUND(balance_after, 2)
            END
        ), '|',
        MAX(
            CASE
                WHEN
                    account_id = 103
                    AND counterparty_account_id = 101
                    AND entry_type = 'Credit'
                    THEN ROUND(balance_after, 2)
            END
        )
    ) AS actual_result,
    CASE
        WHEN
            COUNT(*) = 2
            AND MAX(
                CASE
                    WHEN
                        account_id = 101
                        AND counterparty_account_id = 103
                        AND entry_type = 'Debit'
                        THEN balance_after
                END
            ) = 12500.00
            AND MAX(
                CASE
                    WHEN
                        account_id = 103
                        AND counterparty_account_id = 101
                        AND entry_type = 'Credit'
                        THEN balance_after
                END
            ) = 22500.00
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM transfer_ledger_entries
WHERE transfer_id = 501;

-- P04_T13: Reject Duplicate Transfer Request (Idempotency) Without Double-Debiting
CALL sp_transfer_between_accounts(501, 1, 101, 103, 2500.00, @tr_dup_code, @tr_dup_msg);
SELECT
    'P04_T13' AS test_id,
    '04-banking-transaction-database' AS project,
    'Transfer test: duplicate transfer_id 501 is rejected and balances remain 12500.00 and 22500.00'
        AS description,
    'ERR_DUPLICATE_TRANSFER_ID|12500.00|22500.00' AS expected_result,
    CONCAT(
        @tr_dup_code, '|',
        (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 101), '|',
        (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 103)
    ) AS actual_result,
    CASE
        WHEN
            @tr_dup_code = 'ERR_DUPLICATE_TRANSFER_ID'
            AND (SELECT balance FROM accounts WHERE account_id = 101) = 12500.00
            AND (SELECT balance FROM accounts WHERE account_id = 103) = 22500.00
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status;

-- Restore baseline balances and clear transfer 501 after P04_T11-T13 verification
DELETE FROM transfer_ledger_entries
WHERE transfer_id = 501;
DELETE FROM account_transfers
WHERE transfer_id = 501;
UPDATE accounts
SET balance = 15000.00
WHERE account_id = 101;
UPDATE accounts
SET balance = 20000.00
WHERE account_id = 103;

-- P04_T14: Reject Missing Source Account Without Crediting Destination Account (Tests NOT FOUND handler)
CALL sp_transfer_between_accounts(502, 1, 999, 103, 1000.00, @tr_ms_code, @tr_ms_msg);
SELECT
    'P04_T14' AS test_id,
    '04-banking-transaction-database' AS project,
    'Transfer test: missing source account 999 returns ERR_SOURCE_ACCOUNT_NOT_FOUND via NOT FOUND handler'
        AS description,
    'ERR_SOURCE_ACCOUNT_NOT_FOUND|20000.00|0' AS expected_result,
    CONCAT(
        @tr_ms_code, '|',
        (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 103), '|',
        (SELECT COUNT(*) FROM transfer_ledger_entries WHERE transfer_id = 502)
    ) AS actual_result,
    CASE
        WHEN
            @tr_ms_code = 'ERR_SOURCE_ACCOUNT_NOT_FOUND'
            AND (SELECT balance FROM accounts WHERE account_id = 103) = 20000.00
            AND (SELECT COUNT(*) FROM transfer_ledger_entries WHERE transfer_id = 502) = 0
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status;

-- P04_T15: Reject Missing Destination Account Without Debiting Source Account (Tests NOT FOUND handler)
CALL sp_transfer_between_accounts(503, 1, 101, 999, 1000.00, @tr_md_code, @tr_md_msg);
SELECT
    'P04_T15' AS test_id,
    '04-banking-transaction-database' AS project,
    'Transfer test: missing destination account 999 returns ERR_DEST_ACCOUNT_NOT_FOUND via NOT FOUND handler'
        AS description,
    'ERR_DEST_ACCOUNT_NOT_FOUND|15000.00|0' AS expected_result,
    CONCAT(
        @tr_md_code, '|',
        (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 101), '|',
        (SELECT COUNT(*) FROM transfer_ledger_entries WHERE transfer_id = 503)
    ) AS actual_result,
    CASE
        WHEN
            @tr_md_code = 'ERR_DEST_ACCOUNT_NOT_FOUND'
            AND (SELECT balance FROM accounts WHERE account_id = 101) = 15000.00
            AND (SELECT COUNT(*) FROM transfer_ledger_entries WHERE transfer_id = 503) = 0
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status;

-- P04_T16: Reject Insufficient Source Balance Without Altering Either Account
CALL sp_transfer_between_accounts(504, 6, 106, 101, 9000.00, @tr_ib_code, @tr_ib_msg);
SELECT
    'P04_T16' AS test_id,
    '04-banking-transaction-database' AS project,
    'Transfer test: insufficient balance on account 106 (3000.00) rejects 9000.00 transfer cleanly'
        AS description,
    'ERR_INSUFFICIENT_BALANCE|3000.00|15000.00' AS expected_result,
    CONCAT(
        @tr_ib_code, '|',
        (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 106), '|',
        (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 101)
    ) AS actual_result,
    CASE
        WHEN
            @tr_ib_code = 'ERR_INSUFFICIENT_BALANCE'
            AND (SELECT balance FROM accounts WHERE account_id = 106) = 3000.00
            AND (SELECT balance FROM accounts WHERE account_id = 101) = 15000.00
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status;

-- P04_T17: Reject Negative Transfer Amount
CALL sp_transfer_between_accounts(505, 1, 101, 103, -250.00, @tr_ia_code, @tr_ia_msg);
SELECT
    'P04_T17' AS test_id,
    '04-banking-transaction-database' AS project,
    'Transfer test: negative transfer amount (-250.00) is rejected with ERR_INVALID_AMOUNT' AS description,
    'ERR_INVALID_AMOUNT|15000.00' AS expected_result,
    CONCAT(@tr_ia_code, '|', (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 101)) AS actual_result,
    CASE
        WHEN
            @tr_ia_code = 'ERR_INVALID_AMOUNT'
            AND (SELECT balance FROM accounts WHERE account_id = 101) = 15000.00
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status;

-- P04_T18: Reject Same Source and Destination Account
CALL sp_transfer_between_accounts(506, 1, 101, 101, 500.00, @tr_sa_code, @tr_sa_msg);
SELECT
    'P04_T18' AS test_id,
    '04-banking-transaction-database' AS project,
    'Transfer test: identical source and destination account (101 -> 101) is rejected with ERR_SAME_ACCOUNT'
        AS description,
    'ERR_SAME_ACCOUNT|15000.00' AS expected_result,
    CONCAT(@tr_sa_code, '|', (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 101)) AS actual_result,
    CASE
        WHEN
            @tr_sa_code = 'ERR_SAME_ACCOUNT'
            AND (SELECT balance FROM accounts WHERE account_id = 101) = 15000.00
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status;

-- P04_T19: Reject Unauthorized Transfer (Initiating Customer Does Not Own Source Account)
CALL sp_transfer_between_accounts(507, 3, 101, 103, 500.00, @tr_ua_code, @tr_ua_msg);
SELECT
    'P04_T19' AS test_id,
    '04-banking-transaction-database' AS project,
    'Transfer test: customer 3 attempting transfer from customer 1 account 101 is rejected' AS description,
    'ERR_UNAUTHORIZED_TRANSFER|15000.00|20000.00' AS expected_result,
    CONCAT(
        @tr_ua_code, '|',
        (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 101), '|',
        (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 103)
    ) AS actual_result,
    CASE
        WHEN
            @tr_ua_code = 'ERR_UNAUTHORIZED_TRANSFER'
            AND (SELECT balance FROM accounts WHERE account_id = 101) = 15000.00
            AND (SELECT balance FROM accounts WHERE account_id = 103) = 20000.00
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status;

-- P04_T20: Reject Ineligible Destination Account (Pending KYC Recipient)
CALL sp_transfer_between_accounts(508, 1, 101, 102, 500.00, @tr_dk_code, @tr_dk_msg);
SELECT
    'P04_T20' AS test_id,
    '04-banking-transaction-database' AS project,
    'Transfer test: transfer to Pending-KYC destination account 102 is rejected with ERR_DEST_INELIGIBLE_KYC'
        AS description,
    'ERR_DEST_INELIGIBLE_KYC|15000.00|8000.00' AS expected_result,
    CONCAT(
        @tr_dk_code, '|',
        (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 101), '|',
        (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 102)
    ) AS actual_result,
    CASE
        WHEN
            @tr_dk_code = 'ERR_DEST_INELIGIBLE_KYC'
            AND (SELECT balance FROM accounts WHERE account_id = 101) = 15000.00
            AND (SELECT balance FROM accounts WHERE account_id = 102) = 8000.00
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status;

-- P04_T21: Genuine Stored-Procedure Rollback Test via Controlled Trigger Failure Injection
-- Installs a temporary BEFORE INSERT trigger on transfer_ledger_entries that raises SQLSTATE '45000'
-- when inserting the second (Credit) leg of transfer_id = 509 (after accounts 101 & 103 have already
-- been updated, account_transfers row 509 has been inserted, and the Debit ledger leg has been inserted).
-- Invokes sp_transfer_between_accounts(509, 1, 101, 103, 1000.00, ...), catches the RESIGNAL exception,
-- drops the temporary trigger, and verifies that sp_transfer_between_accounts rolled back:
--   1. Source balance (101) is unchanged at 15000.00
--   2. Destination balance (103) is unchanged at 20000.00
--   3. 0 rows remain in account_transfers for transfer_id = 509
--   4. 0 rows remain in transfer_ledger_entries for transfer_id = 509
--   5. SQLSTATE '45000' / errno 1644 was caught from RESIGNAL.
DROP TRIGGER IF EXISTS trg_inject_credit_ledger_failure;
DROP PROCEDURE IF EXISTS sp_test_p04_t21_rollback_on_failure;

-- noqa: disable=PRS,LXR
DELIMITER $$

CREATE TRIGGER trg_inject_credit_ledger_failure
BEFORE INSERT ON transfer_ledger_entries
FOR EACH ROW
BEGIN
    IF NEW.transfer_id = 509 AND NEW.entry_type = 'Credit' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Injected failure on Credit ledger leg to test procedure EXIT HANDLER rollback';
    END IF;
END$$

CREATE PROCEDURE sp_test_p04_t21_rollback_on_failure(
    OUT p_caught_sqlstate CHAR(5),
    OUT p_caught_errno INT
)
BEGIN
    DECLARE v_rc VARCHAR(40) DEFAULT NULL;
    DECLARE v_rm VARCHAR(120) DEFAULT NULL;

    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1
            p_caught_sqlstate = RETURNED_SQLSTATE,
            p_caught_errno = MYSQL_ERRNO;
    END;

    SET p_caught_sqlstate = '00000';
    SET p_caught_errno = 0;

    CALL sp_transfer_between_accounts(509, 1, 101, 103, 1000.00, v_rc, v_rm);
END$$

DELIMITER ;
-- noqa: enable=PRS,LXR

CALL sp_test_p04_t21_rollback_on_failure(@t21_sqlstate, @t21_errno);
DROP TRIGGER IF EXISTS trg_inject_credit_ledger_failure;
DROP PROCEDURE IF EXISTS sp_test_p04_t21_rollback_on_failure;

SELECT
    'P04_T21' AS test_id,
    '04-banking-transaction-database' AS project,
    CONCAT(
        'Transfer test: mid-procedure failure on Credit ledger leg triggers EXIT HANDLER rollback',
        ' of balances, header, and Debit leg'
    ) AS description,
    '45000|15000.00|20000.00|0|0' AS expected_result,
    CONCAT(
        @t21_sqlstate, '|',
        (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 101), '|',
        (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 103), '|',
        (SELECT COUNT(*) FROM account_transfers WHERE transfer_id = 509), '|',
        (SELECT COUNT(*) FROM transfer_ledger_entries WHERE transfer_id = 509)
    ) AS actual_result,
    CASE
        WHEN @t21_sqlstate = '45000'
            AND (SELECT balance FROM accounts WHERE account_id = 101) = 15000.00
            AND (SELECT balance FROM accounts WHERE account_id = 103) = 20000.00
            AND (SELECT COUNT(*) FROM account_transfers WHERE transfer_id = 509) = 0
            AND (SELECT COUNT(*) FROM transfer_ledger_entries WHERE transfer_id = 509) = 0
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status;

-- P04_T22: Reject Invalid or Zero Account/Transfer IDs
CALL sp_transfer_between_accounts(0, 1, 101, 103, 500.00, @tr_id_code1, @tr_id_msg1);
CALL sp_transfer_between_accounts(510, 1, 0, -5, 500.00, @tr_id_code2, @tr_id_msg2);
SELECT
    'P04_T22' AS test_id,
    '04-banking-transaction-database' AS project,
    'Transfer test: zero or negative transfer/account IDs are rejected with ERR_INVALID_ACCOUNT_ID' AS description,
    'ERR_INVALID_ACCOUNT_ID|ERR_INVALID_ACCOUNT_ID|15000.00|0' AS expected_result,
    CONCAT(
        @tr_id_code1, '|',
        @tr_id_code2, '|',
        (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 101), '|',
        (SELECT COUNT(*) FROM account_transfers WHERE transfer_id IN (0, 510))
    ) AS actual_result,
    CASE
        WHEN @tr_id_code1 = 'ERR_INVALID_ACCOUNT_ID'
            AND @tr_id_code2 = 'ERR_INVALID_ACCOUNT_ID'
            AND (SELECT balance FROM accounts WHERE account_id = 101) = 15000.00
            AND (SELECT COUNT(*) FROM account_transfers WHERE transfer_id IN (0, 510)) = 0
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status;

-- P04_T23: Reject Ineligible Source Account (Pending KYC Sender)
-- Customer 2 (Neha Patel, kyc_status = 'Pending') owns Account 102 (balance = 8000.00).
-- The customer attempts a transfer to Verified Account 101.
CALL sp_transfer_between_accounts(511, 2, 102, 101, 500.00, @tr_sk_code, @tr_sk_msg);
SELECT
    'P04_T23' AS test_id,
    '04-banking-transaction-database' AS project,
    CONCAT(
        'Transfer test: outbound transfer from Pending-KYC source account 102 is rejected',
        ' with ERR_SOURCE_INELIGIBLE_KYC'
    ) AS description,
    'ERR_SOURCE_INELIGIBLE_KYC|8000.00|15000.00|0' AS expected_result,
    CONCAT(
        @tr_sk_code, '|',
        (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 102), '|',
        (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 101), '|',
        (SELECT COUNT(*) FROM transfer_ledger_entries WHERE transfer_id = 511)
    ) AS actual_result,
    CASE
        WHEN @tr_sk_code = 'ERR_SOURCE_INELIGIBLE_KYC'
            AND (SELECT balance FROM accounts WHERE account_id = 102) = 8000.00
            AND (SELECT balance FROM accounts WHERE account_id = 101) = 15000.00
            AND (SELECT COUNT(*) FROM transfer_ledger_entries WHERE transfer_id = 511) = 0
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status;

-- P04_T24: Reject Zero and NULL Transfer Amounts
CALL sp_transfer_between_accounts(512, 1, 101, 103, 0.00, @tr_za_code, @tr_za_msg);
CALL sp_transfer_between_accounts(513, 1, 101, 103, NULL, @tr_na_code, @tr_na_msg);
SELECT
    'P04_T24' AS test_id,
    '04-banking-transaction-database' AS project,
    'Transfer test: zero (0.00) and NULL transfer amounts are rejected with ERR_INVALID_AMOUNT' AS description,
    'ERR_INVALID_AMOUNT|ERR_INVALID_AMOUNT|15000.00|0' AS expected_result,
    CONCAT(
        @tr_za_code, '|',
        @tr_na_code, '|',
        (SELECT ROUND(balance, 2) FROM accounts WHERE account_id = 101), '|',
        (SELECT COUNT(*) FROM account_transfers WHERE transfer_id IN (512, 513))
    ) AS actual_result,
    CASE
        WHEN @tr_za_code = 'ERR_INVALID_AMOUNT'
            AND @tr_na_code = 'ERR_INVALID_AMOUNT'
            AND (SELECT balance FROM accounts WHERE account_id = 101) = 15000.00
            AND (SELECT COUNT(*) FROM account_transfers WHERE transfer_id IN (512, 513)) = 0
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status;
