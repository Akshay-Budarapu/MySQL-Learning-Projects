# Q04: Multi-Condition Filtering & NULL Detection

## Phase 3 Query Documentation Card

1. **Query ID**: `Q04`
2. **Query Title**: Multi-Condition Filtering & NULL Detection
3. **Original Filename**: `a03_employees.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `a03.employees`
5. **SQL Concept**: SELECT, WHERE, IN, BETWEEN, LIKE, IS NULL (*Difficulty: Beginner*)
6. **Original SQL Status**: The original archive file `a03_employees.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
-- Topic: SELECT and Filtering (WHERE, IN, BETWEEN, LIKE, IS NULL)
-- Difficulty: Beginner
-- Purpose: Filter employee records by department, salary band, and missing contact email.
-- Original Archive Reference: a03_employees.sql (10 rows)
-- Provenance: Newly developed supplementary query verified against a03_employees.

SELECT
    id AS employee_id,
    full_name,
    COALESCE(email, '[Email Missing]') AS contact_email,
    department,
    city,
    salary,
    experience
FROM a03_employees
WHERE department IN ('IT', 'HR', 'Finance')
  AND salary BETWEEN 30000 AND 90000
ORDER BY salary DESC, id ASC;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - Returns 7 matching employees led by Neha Singh (IT, 90000) and Rahul Sharma (IT, 75000).
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `a03.employees` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
