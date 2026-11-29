-- Topic: Transactions (START TRANSACTION, SAVEPOINT, COMMIT, ROLLBACK)
-- Difficulty: Advanced
-- Purpose: Execute an atomic merchant payment debit across a04_accounts and a04_transactions.
-- Original Archive Reference: a04_accounts.sql (8 rows) & a04_transactions.sql (10 rows)
-- Provenance: Newly developed supplementary transaction script.

START TRANSACTION;

-- 1. Deduct Rs. 1,500.00 from Account 101 (Amit Shah, initial balance Rs. 15,000.00)
UPDATE a04_accounts
SET balance = balance - 1500.00
WHERE account_id = 101 AND balance >= 1500.00;

SAVEPOINT sp_after_account_debit; -- noqa: PRS

-- 2. Record the successful transaction in a04_transactions
INSERT INTO a04_transactions (
    transaction_id, account_id, merchant_id, amount, transaction_type, payment_status, transaction_date
) VALUES (
    311, 101, 201, 1500.00, 'Debit', 'Success', CURDATE()
);

COMMIT;
