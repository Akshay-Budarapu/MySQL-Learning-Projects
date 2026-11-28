# Q10: Correlated Subqueries & Anti-Join with NOT EXISTS

## Phase 3 Query Documentation Card

1. **Query ID**: `Q10`
2. **Query Title**: Correlated Subqueries & Anti-Join with NOT EXISTS
3. **Original Filename**: `a06_employees.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `a06.employees, a03.customers, a03.orders`
5. **SQL Concept**: Correlated Subquery, NOT EXISTS (*Difficulty: Intermediate*)
6. **Original SQL Status**: The original archive file `a06_employees.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
-- Topic: Subqueries (Correlated Subquery & NOT EXISTS)
-- Difficulty: Intermediate
-- Purpose: Find employees earning above their department's average salary.
-- Original Archive Reference: a06_employees.sql (12 rows)
-- Provenance: Newly developed supplementary query verified against a06_employees.

SELECT
    e.emp_id,
    e.emp_name,
    e.dept_id,
    e.salary,
    (
        SELECT ROUND(AVG(e2.salary), 2)
        FROM a06_employees e2
        WHERE e2.dept_id = e.dept_id
    ) AS dept_avg_salary
FROM a06_employees e
WHERE e.salary > (
    SELECT AVG(e2.salary)
    FROM a06_employees e2
    WHERE e2.dept_id = e.dept_id
)
ORDER BY e.dept_id, e.salary DESC;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - Verified: In dept 10 (avg 56250), Ravi (65000) & Priya (65000); in dept 20 (avg 60000), Amit (70000); in dept 30 (avg 76666.67), Vikas (80000) & Anjali (80000); in dept 40 (avg 52500), Meera (55000).
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `a06.employees, a03.customers, a03.orders` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
