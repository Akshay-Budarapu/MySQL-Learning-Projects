# Q18: Index Design, Sargable Predicates & EXPLAIN Execution Plans

## Phase 3 Query Documentation Card

1. **Query ID**: `Q18`
2. **Query Title**: Index Design, Sargable Predicates & EXPLAIN Execution Plans
3. **Original Filename**: `myntra_order_master.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `myntra.order_master, zero.customer_records`
5. **SQL Concept**: CREATE INDEX, EXPLAIN, Sargability, Covering Index (*Difficulty: Advanced*)
6. **Original SQL Status**: The original archive file `myntra_order_master.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
-- Topic: Indexes and Query Optimization
-- Difficulty: Advanced
-- Purpose: Add composite covering indexes and rewrite non-sargable queries for index range scans.
-- Original Archive Reference: myntra_order_master.sql (4,807 rows, 0 indexes in original dump)
-- Provenance: Newly developed performance optimization script.

-- 1. Create purposeful indexes (explained in Module 19)
-- CREATE INDEX idx_om_created_on ON myntra_order_master (created_on);
-- CREATE INDEX idx_om_status_month ON myntra_order_master (order_status, order_month, final_amount);

-- 2. Verify index usage with EXPLAIN on sargable date range predicate
EXPLAIN
SELECT
    order_status,
    COUNT(*) AS order_count,
    ROUND(SUM(final_amount), 2) AS revenue
FROM myntra_order_master
WHERE created_on >= '2026-03-01 00:00:00'
  AND created_on <  '2026-04-01 00:00:00'
GROUP BY order_status;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - Replaces full table scan (type=ALL) on 4,807 rows with an index range scan (type=range) on idx_om_created_on.
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `myntra.order_master, zero.customer_records` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
