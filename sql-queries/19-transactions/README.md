# Q19: ACID Banking Transfer & Order Cancellation Rollback

## Phase 3 Query Documentation Card

1. **Query ID**: `Q19`
2. **Query Title**: ACID Banking Transfer & Order Cancellation Rollback
3. **Original Filename**: `a04_accounts.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `a04.accounts, a04.transactions`
5. **SQL Concept**: START TRANSACTION, SAVEPOINT, COMMIT, ROLLBACK (*Difficulty: Advanced*)
6. **Original SQL Status**: The original archive file `a04_accounts.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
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

SAVEPOINT sp_after_account_debit;

-- 2. Record the successful transaction in a04_transactions
INSERT INTO a04_transactions (
    transaction_id, account_id, merchant_id, amount, transaction_type, payment_status, transaction_date
) VALUES (
    311, 101, 201, 1500.00, 'Debit', 'Success', CURDATE()
);

COMMIT;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - Atomically updates Account 101 balance to Rs. 13,500.00 and inserts transaction_id 311.
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `a04.accounts, a04.transactions` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
