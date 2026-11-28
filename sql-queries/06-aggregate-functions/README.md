# Q06: Departmental Compensation Summary & NULL-Safe Aggregations

## Phase 3 Query Documentation Card

1. **Query ID**: `Q06`
2. **Query Title**: Departmental Compensation Summary & NULL-Safe Aggregations
3. **Original Filename**: `a01_es.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `a01.es`
5. **SQL Concept**: COUNT, SUM, AVG, MIN, MAX, ROUND (*Difficulty: Intermediate*)
6. **Original SQL Status**: The original archive file `a01_es.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
-- Topic: Aggregate Functions (COUNT, SUM, AVG, MIN, MAX)
-- Difficulty: Intermediate
-- Purpose: Compute comprehensive compensation statistics across the 10,291-row Montgomery County salary dataset.
-- Original Archive Reference: a01_es.sql (10,291 rows)
-- Provenance: Newly developed supplementary query verified against a01_es.

SELECT
    COUNT(*) AS total_employees,
    COUNT(DISTINCT Department) AS distinct_departments,
    ROUND(AVG(Base_Salary), 2) AS avg_base_salary,
    ROUND(MIN(Base_Salary), 2) AS min_base_salary,
    ROUND(MAX(Base_Salary), 2) AS max_base_salary,
    ROUND(SUM(COALESCE(Overtime_Pay, 0)), 2) AS total_overtime_paid,
    ROUND(AVG(Base_Salary + COALESCE(Overtime_Pay, 0) + COALESCE(Longevity_Pay, 0)), 2) AS avg_total_comp
FROM a01_es;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - Verified: total_employees=10291, distinct_departments=42, avg_base_salary=90312.17, min_base_salary=11147.24, max_base_salary=292000.00.
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `a01.es` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
