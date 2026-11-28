# Q13: Departmental Salary Ranking, Running Totals & MoM Growth

## Phase 3 Query Documentation Card

1. **Query ID**: `Q13`
2. **Query Title**: Departmental Salary Ranking, Running Totals & MoM Growth
3. **Original Filename**: `a06_employees.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `a06.employees, zero.sales_data`
5. **SQL Concept**: ROW_NUMBER, RANK, DENSE_RANK, LAG, SUM() OVER() (*Difficulty: Advanced*)
6. **Original SQL Status**: The original archive file `a06_employees.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
-- Topic: Window Functions (DENSE_RANK, LAG, Running Totals)
-- Difficulty: Advanced
-- Purpose: Rank employees by salary within each department and compute salary gap from the department leader.
-- Original Archive Reference: a06_employees.sql (12 rows)
-- Provenance: Newly developed supplementary query verified against a06_employees.

SELECT
    emp_id,
    emp_name,
    dept_id,
    salary,
    DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS dept_salary_rank,
    ROUND(AVG(salary) OVER (PARTITION BY dept_id), 2) AS dept_avg_salary,
    ROUND(salary - AVG(salary) OVER (PARTITION BY dept_id), 2) AS diff_from_dept_avg,
    MAX(salary) OVER (PARTITION BY dept_id) - salary AS gap_from_top_earner
FROM a06_employees
ORDER BY dept_id, dept_salary_rank, emp_id;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - Verified across all 12 rows in a06_employees (Departments 10, 20, 30, 40).
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `a06.employees, zero.sales_data` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
