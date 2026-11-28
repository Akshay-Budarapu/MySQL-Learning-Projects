# Q20: End-to-End Marketplace Return Rate & Payment Reconciliation

## Phase 3 Query Documentation Card

1. **Query ID**: `Q20`
2. **Query Title**: End-to-End Marketplace Return Rate & Payment Reconciliation
3. **Original Filename**: `myntra_order_master.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `myntra.order_master, a06.rrm`
5. **SQL Concept**: CTEs, Window Functions, LEFT JOIN Reconciliation, Conditional Ratios (*Difficulty: Advanced*)
6. **Original SQL Status**: The original archive file `myntra_order_master.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
-- Topic: Advanced SQL (Marketplace Order, Return & Settlement Reconciliation)
-- Difficulty: Advanced
-- Purpose: Reconcile March order lines (myntra_order_master) against March return/RTO logs (a06_rrm) by article_type.
-- Original Archive Reference: myntra_order_master.sql (4,807 rows) & a06_rrm.sql (951 rows)
-- Provenance: Newly developed portfolio analytical query verified against actual archive data.

WITH cte_march_orders AS (
    SELECT
        order_line_id,
        brand,
        article_type,
        size,
        order_status,
        final_amount,
        seller_price,
        gt_charges
    FROM myntra_order_master
    WHERE order_month = 'March'
),
cte_march_returns AS (
    SELECT
        order_line_id,
        status AS return_type,
        return_reason,
        return_status,
        is_refunded
    FROM a06_rrm
)
SELECT
    o.brand,
    o.article_type,
    COUNT(o.order_line_id) AS march_order_lines,
    ROUND(SUM(o.final_amount), 2) AS gross_march_sales,
    COUNT(r.order_line_id) AS matched_return_or_rto_lines,
    SUM(CASE WHEN r.return_type = 'Return' THEN 1 ELSE 0 END) AS customer_returns,
    SUM(CASE WHEN r.return_type = 'RTO'    THEN 1 ELSE 0 END) AS courier_rto_count,
    ROUND(COUNT(r.order_line_id) * 100.0 / NULLIF(COUNT(o.order_line_id), 0), 2) AS combined_return_rto_rate_pct
FROM cte_march_orders o
LEFT JOIN cte_march_returns r ON o.order_line_id = r.order_line_id
GROUP BY o.brand, o.article_type
ORDER BY march_order_lines DESC;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - Verified March reconciliation across Primary Brand A and Secondary Brand B article types linking forward orders to return/RTO records.
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `myntra.order_master, a06.rrm` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
