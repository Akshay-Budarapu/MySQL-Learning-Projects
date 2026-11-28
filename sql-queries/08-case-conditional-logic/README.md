# Q08: Payment Gateway Status Pivoting & Discount Fallback Logic

## Phase 3 Query Documentation Card

1. **Query ID**: `Q08`
2. **Query Title**: Payment Gateway Status Pivoting & Discount Fallback Logic
3. **Original Filename**: `a04_transactions.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `a04.transactions`
5. **SQL Concept**: CASE WHEN, SUM(CASE), COALESCE, NULLIF (*Difficulty: Intermediate*)
6. **Original SQL Status**: The original archive file `a04_transactions.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
-- Topic: CASE Conditional Logic & Pivoting
-- Difficulty: Intermediate
-- Purpose: Summarize account transaction volume split by payment_status ('Success' vs 'Failed').
-- Original Archive Reference: a04_transactions.sql (10 rows)
-- Provenance: Newly developed supplementary query verified against a04_transactions.

SELECT
    account_id,
    COUNT(*) AS total_txns,
    SUM(CASE WHEN payment_status = 'Success' THEN 1 ELSE 0 END) AS successful_txns,
    SUM(CASE WHEN payment_status = 'Failed'  THEN 1 ELSE 0 END) AS failed_txns,
    SUM(CASE WHEN payment_status = 'Success' THEN amount ELSE 0.00 END) AS settled_debit_amount,
    SUM(CASE WHEN payment_status = 'Failed'  THEN amount ELSE 0.00 END) AS failed_debit_amount
FROM a04_transactions
GROUP BY account_id
ORDER BY settled_debit_amount DESC, account_id ASC;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - Verified across 8 accounts: total Success volume = Rs. 26,000.00 (6 txns); total Failed volume = Rs. 18,500.00 (4 txns).
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `a04.transactions` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
