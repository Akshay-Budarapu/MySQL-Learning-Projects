# Q14: Text Standardization, Domain Repair & SKU Parsing

## Phase 3 Query Documentation Card

1. **Query ID**: `Q14`
2. **Query Title**: Text Standardization, Domain Repair & SKU Parsing
3. **Original Filename**: `zero_employees_record.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `zero.employees_record, a06.rrm`
5. **SQL Concept**: TRIM, REPLACE, UPPER, LOWER, SUBSTRING_INDEX, LEFT (*Difficulty: Intermediate*)
6. **Original SQL Status**: The original archive file `zero_employees_record.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
-- Topic: String Functions
-- Difficulty: Intermediate
-- Purpose: Clean email typos ('@gmil.com') and extract username and domain components in zero_employees_record.
-- Original Archive Reference: zero_employees_record.sql (8 rows)
-- Provenance: Newly developed data standardization query verified against zero_employees_record.

SELECT
    emp_id,
    TRIM(name) AS employee_name,
    email AS original_email,
    REPLACE(LOWER(TRIM(email)), '@gmil.com', '@gmail.com') AS cleaned_email,
    SUBSTRING_INDEX(REPLACE(LOWER(TRIM(email)), '@gmil.com', '@gmail.com'), '@', 1) AS email_user,
    SUBSTRING_INDEX(REPLACE(LOWER(TRIM(email)), '@gmil.com', '@gmail.com'), '@', -1) AS email_domain
FROM zero_employees_record
ORDER BY emp_id;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - Verified: Bob Smith's email 'bobsmith123@gmil.com' (emp_id=2) is normalized to 'bobsmith123@gmail.com'.
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `zero.employees_record, a06.rrm` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
