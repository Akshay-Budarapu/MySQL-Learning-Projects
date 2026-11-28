-- Module 05: SQL Command Categories - Complete Demonstration
-- Target: MySQL 8.0+

-- ==========================================
-- 1. DDL (Data Definition Language)
-- ==========================================
CREATE DATABASE IF NOT EXISTS mod05_categories;
USE mod05_categories;

CREATE TABLE IF NOT EXISTS accounts_demo (
    account_id INT NOT NULL,
    customer_id INT NOT NULL,
    account_type VARCHAR(20) NOT NULL,
    balance DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (account_id)
) ENGINE=InnoDB;

-- ==========================================
-- 2. DML (Data Manipulation Language)
-- ==========================================
INSERT INTO accounts_demo (account_id, customer_id, account_type, balance) VALUES
(101, 1, 'Savings', 15000.00),
(102, 2, 'Current', 8000.00)
ON DUPLICATE KEY UPDATE balance = VALUES(balance);

-- ==========================================
-- 3. TCL (Transaction Control Language)
-- ==========================================
START TRANSACTION;
UPDATE accounts_demo SET balance = balance - 2000.00 WHERE account_id = 101;
SAVEPOINT after_debit;
UPDATE accounts_demo SET balance = balance + 2000.00 WHERE account_id = 102;
COMMIT;

-- ==========================================
-- 4. DQL (Data Query Language)
-- ==========================================
SELECT
    account_id,
    customer_id,
    account_type,
    balance
FROM accounts_demo
ORDER BY account_id;

-- ==========================================
-- 5. DCL (Data Control Language - syntax example)
-- ==========================================
-- CREATE USER IF NOT EXISTS 'report_reader'@'localhost' IDENTIFIED BY 'StrongPass#2026';
-- GRANT SELECT ON mod05_categories.* TO 'report_reader'@'localhost';
-- REVOKE SELECT ON mod05_categories.* FROM 'report_reader'@'localhost';

DROP DATABASE mod05_categories;
