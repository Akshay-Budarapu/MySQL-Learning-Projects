-- Module 20: Transactions, ACID, Parameterized Queries & Security
-- Target: MySQL 8.0+

CREATE DATABASE IF NOT EXISTS mod20_security;
USE mod20_security;

CREATE TABLE bank_accounts (
    account_id INT NOT NULL,
    customer_name VARCHAR(60) NOT NULL,
    balance DECIMAL(12, 2) NOT NULL,
    PRIMARY KEY (account_id),
    CONSTRAINT chk_non_negative_balance CHECK (balance >= 0)
) ENGINE=InnoDB;

INSERT INTO bank_accounts VALUES
(101, 'Amit Shah', 15000.00),
(102, 'Neha Patel', 8000.00);

-- 1. Atomic Fund Transfer using START TRANSACTION, SAVEPOINT, and COMMIT
START TRANSACTION;

UPDATE bank_accounts SET balance = balance - 3000.00 WHERE account_id = 101;
SAVEPOINT sp_after_debit;

UPDATE bank_accounts SET balance = balance + 3000.00 WHERE account_id = 102;

-- Verify balances before committing
SELECT * FROM bank_accounts;
COMMIT;

-- 2. Parameterized Query (Prepared Statement) preventing SQL Injection
SET @target_account = 101;
PREPARE get_acct_stmt FROM 'SELECT account_id, customer_name, balance FROM bank_accounts WHERE account_id = ?';
EXECUTE get_acct_stmt USING @target_account;
DEALLOCATE PREPARE get_acct_stmt;

DROP DATABASE mod20_security;
