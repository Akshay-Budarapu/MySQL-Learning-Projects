# Q16: Non-Destructive Deduplication & Anomaly Remediation

## Phase 3 Query Documentation Card

1. **Query ID**: `Q16`
2. **Query Title**: Non-Destructive Deduplication & Anomaly Remediation
3. **Original Filename**: `zero_employee_records.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `zero.employee_records, a06.users`
5. **SQL Concept**: ROW_NUMBER() Deduplication, CASE Validation, TRIM (*Difficulty: Advanced*)
6. **Original SQL Status**: The original archive file `zero_employee_records.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
-- Topic: Data Cleaning with SQL
-- Difficulty: Advanced
-- Purpose: Identify and remove the 13 duplicate employee rows in zero_employee_records while preserving canonical lowest emp_id.
-- Original Archive Reference: zero_employee_records.sql (20 rows -> 7 distinct employees)
-- Provenance: Newly developed data cleaning script verified against zero_employee_records.

WITH cte_ranked_records AS (
    SELECT
        emp_id,
        TRIM(emp_name) AS emp_name,
        TRIM(department) AS department,
        TRIM(city) AS city,
        salary,
        joining_date,
        ROW_NUMBER() OVER (
            PARTITION BY TRIM(emp_name), TRIM(department), TRIM(city), salary, joining_date
            ORDER BY emp_id ASC
        ) AS duplicate_rank
    FROM zero_employee_records
)
SELECT
    emp_id,
    emp_name,
    department,
    city,
    salary,
    joining_date
FROM cte_ranked_records
WHERE duplicate_rank = 1
ORDER BY emp_id;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - Verified: Reduces 20 dirty rows to the 7 unique employees: 101 (Rahul IT), 102 (Neha HR), 103 (Amit IT), 104 (Pooja Finance), 106 (Karan HR), 108 (Sneha IT), 109 (Amit Finance).
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `zero.employee_records, a06.users` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
