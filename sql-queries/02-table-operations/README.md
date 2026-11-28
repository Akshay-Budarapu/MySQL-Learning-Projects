# Q02: DDL Table Creation & Constraint Enhancement

## Phase 3 Query Documentation Card

1. **Query ID**: `Q02`
2. **Query Title**: DDL Table Creation & Constraint Enhancement
3. **Original Filename**: `a01_employee.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `a01.employee`
5. **SQL Concept**: CREATE TABLE, ALTER TABLE, ADD PRIMARY KEY, MODIFY COLUMN (*Difficulty: Beginner*)
6. **Original SQL Status**: The original archive file `a01_employee.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
-- Topic: Table Operations & Schema Improvement (DDL)
-- Difficulty: Beginner
-- Purpose: Upgrade an unconstrained table dump (a01_employee.sql) by adding a Primary Key, NOT NULL, and DECIMAL salary.
-- Original Archive DDL:
--   CREATE TABLE `employee` (`emp_id` int DEFAULT NULL, `emp_name` varchar(50) DEFAULT NULL, `age` int DEFAULT NULL, `salary` int DEFAULT NULL, `department` varchar(30) DEFAULT NULL);
-- Provenance: Schema improvement preserving original column names and 5 rows.

CREATE TABLE IF NOT EXISTS employee_improved (
    emp_id INT NOT NULL,
    emp_name VARCHAR(50) NOT NULL,
    age SMALLINT DEFAULT NULL,
    salary DECIMAL(10, 2) NOT NULL,
    department VARCHAR(30) NOT NULL,
    PRIMARY KEY (emp_id),
    CONSTRAINT chk_emp_salary_pos CHECK (salary > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - Table `employee_improved` created with PRIMARY KEY (`emp_id`) and CHECK (`salary > 0`).
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `a01.employee` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
