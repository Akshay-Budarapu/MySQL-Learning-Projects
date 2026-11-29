-- =============================================================================
-- Project 04: Banking and Transaction Management - Production & Audit Schema
-- Target: MySQL 8.0.44+ (InnoDB, utf8mb4_0900_ai_ci)
-- Educational Demonstration Note: Illustrates relational constraints, row-level
-- locking, and transactional safety in MySQL 8.0; not production financial software.
-- =============================================================================

CREATE DATABASE IF NOT EXISTS proj04_banking_ledger
CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE proj04_banking_ledger;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS transfer_ledger_entries;
DROP TABLE IF EXISTS account_transfers;
DROP TABLE IF EXISTS transactions_raw_staging;
DROP TABLE IF EXISTS merchants_raw_staging;
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS merchants;
DROP TABLE IF EXISTS accounts;
DROP TABLE IF EXISTS customer;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Customer KYC Table (from a04_customer.sql)
CREATE TABLE customer (
    customer_id INT NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    kyc_status VARCHAR(20) NOT NULL,
    PRIMARY KEY (customer_id),
    CONSTRAINT chk_customer_kyc CHECK (kyc_status IN ('Verified', 'Pending', 'Rejected'))
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 2. Bank Accounts Table (from a04_accounts.sql)
CREATE TABLE accounts (
    account_id INT NOT NULL,
    customer_id INT NOT NULL,
    account_type VARCHAR(20) NOT NULL,
    balance DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (account_id),
    CONSTRAINT chk_accounts_type CHECK (account_type IN ('Savings', 'Current')),
    CONSTRAINT chk_accounts_balance_nonneg CHECK (balance >= 0.00),
    CONSTRAINT fk_accounts_customer
    FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 3. Raw Staging Tables (preserving the exact a04_merchants & a04_transactions orphan defect)
CREATE TABLE merchants_raw_staging (
    merchant_id INT NOT NULL PRIMARY KEY,
    merchant_name VARCHAR(100) NOT NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE transactions_raw_staging (
    transaction_id INT NOT NULL PRIMARY KEY,
    account_id INT NOT NULL,
    merchant_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    transaction_type VARCHAR(10) NOT NULL,
    payment_status VARCHAR(20) NOT NULL,
    transaction_date DATE NOT NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 4. Reconciled Production Merchants Table (includes merchant_id = 204 so FK integrity holds)
CREATE TABLE merchants (
    merchant_id INT NOT NULL,
    merchant_name VARCHAR(100) NOT NULL,
    is_reconciled_placeholder TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (merchant_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 5. Reconciled Production Merchant Transactions Table (with strict FOREIGN KEY & CHECK constraints)
CREATE TABLE transactions (
    transaction_id INT NOT NULL,
    account_id INT NOT NULL,
    merchant_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    transaction_type VARCHAR(10) NOT NULL,
    payment_status VARCHAR(20) NOT NULL,
    transaction_date DATE NOT NULL,
    PRIMARY KEY (transaction_id),
    CONSTRAINT chk_transactions_amount_pos CHECK (amount > 0.00),
    CONSTRAINT chk_transactions_type CHECK (transaction_type IN ('Debit', 'Credit')),
    CONSTRAINT chk_transactions_status CHECK (payment_status IN ('Success', 'Failed', 'Pending')),
    CONSTRAINT fk_transactions_account
    FOREIGN KEY (account_id) REFERENCES accounts (account_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_transactions_merchant
    FOREIGN KEY (merchant_id) REFERENCES merchants (merchant_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 6. Account-to-Account Transfer Header Table (enforces distinct endpoints & positive amount)
CREATE TABLE account_transfers (
    transfer_id INT NOT NULL,
    initiating_customer_id INT NOT NULL,
    from_account_id INT NOT NULL,
    to_account_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    transfer_status VARCHAR(20) NOT NULL,
    transfer_date DATE NOT NULL,
    PRIMARY KEY (transfer_id),
    CONSTRAINT chk_transfer_amount_pos CHECK (amount > 0.00),
    CONSTRAINT chk_transfer_status CHECK (transfer_status IN ('Success', 'Failed')),
    CONSTRAINT fk_transfer_customer
    FOREIGN KEY (initiating_customer_id) REFERENCES customer (customer_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_transfer_from_acct
    FOREIGN KEY (from_account_id) REFERENCES accounts (account_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_transfer_to_acct
    FOREIGN KEY (to_account_id) REFERENCES accounts (account_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
-- Enforce distinct source and destination accounts using triggers.
-- This avoids the MySQL 8.0.44 CHECK constraint / foreign key conflict.

-- noqa: disable=PRS,LXR
DELIMITER $$

CREATE TRIGGER trg_account_transfers_distinct_accounts_bi
BEFORE INSERT ON account_transfers
FOR EACH ROW
BEGIN
    IF NEW.from_account_id = NEW.to_account_id THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Source and destination accounts must be different';
    END IF;
END$$

CREATE TRIGGER trg_account_transfers_distinct_accounts_bu
BEFORE UPDATE ON account_transfers
FOR EACH ROW
BEGIN
    IF NEW.from_account_id = NEW.to_account_id THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Source and destination accounts must be different';
    END IF;
END$$

DELIMITER ;
-- noqa: enable=PRS,LXR

-- 7. Double-Entry Transfer Ledger Entries Table (records paired Debit & Credit legs per transfer)
CREATE TABLE transfer_ledger_entries (
    ledger_entry_id INT NOT NULL AUTO_INCREMENT,
    transfer_id INT NOT NULL,
    account_id INT NOT NULL,
    counterparty_account_id INT NOT NULL,
    entry_type VARCHAR(10) NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    balance_after DECIMAL(10, 2) NOT NULL,
    entry_date DATE NOT NULL,
    PRIMARY KEY (ledger_entry_id),
    UNIQUE KEY uq_transfer_entry_leg (transfer_id, entry_type),
    CONSTRAINT chk_tle_entry_type CHECK (entry_type IN ('Debit', 'Credit')),
    CONSTRAINT chk_tle_amount_pos CHECK (amount > 0.00),
    CONSTRAINT chk_tle_balance_nonneg CHECK (balance_after >= 0.00),
    CONSTRAINT fk_tle_transfer
    FOREIGN KEY (transfer_id) REFERENCES account_transfers (transfer_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_tle_account
    FOREIGN KEY (account_id) REFERENCES accounts (account_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_tle_counterparty
    FOREIGN KEY (counterparty_account_id) REFERENCES accounts (account_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
