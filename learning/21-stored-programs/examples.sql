-- Module 21: Stored Procedures, Functions, Triggers, and Events (Supplementary Material)
-- Target: MySQL 8.0+

CREATE DATABASE IF NOT EXISTS mod21_programs;
USE mod21_programs;

CREATE TABLE accounts (
    account_id INT NOT NULL PRIMARY KEY,
    balance DECIMAL(12, 2) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE account_audit_log (
    log_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    account_id INT NOT NULL,
    old_balance DECIMAL(12, 2),
    new_balance DECIMAL(12, 2),
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

INSERT INTO accounts VALUES (101, 15000.00), (102, 8000.00);

DELIMITER $$

-- 1. Deterministic Stored Function: Calculate net order item total after nullable discount
CREATE FUNCTION fn_calc_net_line_total(
    p_qty INT,
    p_price DECIMAL(10, 2),
    p_discount DECIMAL(10, 2)
)
RETURNS DECIMAL(12, 2)
DETERMINISTIC
NO SQL
BEGIN
    RETURN (p_qty * p_price) - COALESCE(p_discount, 0.00);
END$$

-- 2. AFTER UPDATE Trigger: Automatically record balance changes in account_audit_log
CREATE TRIGGER trg_accounts_after_update
AFTER UPDATE ON accounts
FOR EACH ROW
BEGIN
    IF OLD.balance <> NEW.balance THEN
        INSERT INTO account_audit_log (account_id, old_balance, new_balance)
        VALUES (NEW.account_id, OLD.balance, NEW.balance);
    END IF;
END$$

-- 3. Stored Procedure with IN/OUT parameters and IF validation
CREATE PROCEDURE sp_process_debit(
    IN p_account_id INT,
    IN p_amount DECIMAL(12, 2),
    OUT p_status_msg VARCHAR(100)
)
BEGIN
    DECLARE v_current_bal DECIMAL(12, 2);

    SELECT balance INTO v_current_bal
    FROM accounts
    WHERE account_id = p_account_id;

    IF v_current_bal IS NULL THEN
        SET p_status_msg = 'ERROR: Account not found';
    ELSEIF v_current_bal < p_amount THEN
        SET p_status_msg = 'FAILED: Insufficient balance';
    ELSE
        UPDATE accounts
        SET balance = balance - p_amount
        WHERE account_id = p_account_id;
        SET p_status_msg = 'SUCCESS: Debit processed';
    END IF;
END$$

DELIMITER ;

-- Test the function, procedure, and trigger
SELECT fn_calc_net_line_total(2, 250.00, 50.00) AS sample_net_total;

CALL sp_process_debit(101, 2500.00, @result_msg);
SELECT @result_msg AS procedure_status;
SELECT * FROM accounts;
SELECT * FROM account_audit_log;

DROP DATABASE mod21_programs;
