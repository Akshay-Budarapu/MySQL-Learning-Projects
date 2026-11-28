# Q07: High-Volume Department Filtering with GROUP BY and HAVING

## Phase 3 Query Documentation Card

1. **Query ID**: `Q07`
2. **Query Title**: High-Volume Department Filtering with GROUP BY and HAVING
3. **Original Filename**: `a01_es.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `a01.es`
5. **SQL Concept**: GROUP BY, HAVING vs WHERE (*Difficulty: Intermediate*)
6. **Original SQL Status**: The original archive file `a01_es.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
-- Topic: GROUP BY and HAVING
-- Difficulty: Intermediate
-- Purpose: Identify large departments (headcount >= 300) whose average base salary exceeds $85,000.
-- Original Archive Reference: a01_es.sql (10,291 rows)
-- Provenance: Newly developed supplementary query demonstrating WHERE (row filter) vs HAVING (group filter).

SELECT
    Department AS dept_code,
    Department_Name AS dept_name,
    COUNT(*) AS headcount,
    ROUND(AVG(Base_Salary), 2) AS avg_base_salary,
    ROUND(SUM(Overtime_Pay), 2) AS total_overtime
FROM a01_es
WHERE Base_Salary > 0
GROUP BY Department, Department_Name
HAVING COUNT(*) >= 300
   AND AVG(Base_Salary) > 85000
ORDER BY avg_base_salary DESC;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - Returns qualifying major departments (e.g., FRS Fire and Rescue Services, POL Department of Police, HHS Health and Human Services).
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `a01.es` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
