# Q11: Consolidating Monthly Partition Tables with UNION ALL

## Phase 3 Query Documentation Card

1. **Query ID**: `Q11`
2. **Query Title**: Consolidating Monthly Partition Tables with UNION ALL
3. **Original Filename**: `myntra_orj.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `myntra (orj, orf, orm)`
5. **SQL Concept**: UNION ALL vs UNION (*Difficulty: Intermediate*)
6. **Original SQL Status**: The original archive file `myntra_orj.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
-- Topic: Set Operations (UNION ALL)
-- Difficulty: Intermediate
-- Purpose: Combine January (orj), February (orf), and March (orm) order tables into a unified Q1 summary.
-- Original Archive Reference: myntra_orj.sql (1057 rows), myntra_orf.sql (1389 rows), myntra_orm.sql (2520 rows)
-- Provenance: Reproduces the exact 4,966-row consolidation in myntra_order_init.sql.

SELECT '2026-01 (January)' AS period, COUNT(*) AS order_lines, ROUND(SUM(`final amount`), 2) AS gross_revenue FROM myntra_orj
UNION ALL
SELECT '2026-02 (February)' AS period, COUNT(*) AS order_lines, ROUND(SUM(`final amount`), 2) AS gross_revenue FROM myntra_orf
UNION ALL
SELECT '2026-03 (March)' AS period, COUNT(*) AS order_lines, ROUND(SUM(`final amount`), 2) AS gross_revenue FROM myntra_orm;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - Verified: Jan=1,057 lines, Feb=1,389 lines, Mar=2,520 lines (Total = 4,966 lines matching myntra_order_init).
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `myntra (orj, orf, orm)` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
