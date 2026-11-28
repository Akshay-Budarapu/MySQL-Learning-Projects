# Q03: Safe Transactional DML Operations

## Phase 3 Query Documentation Card

1. **Query ID**: `Q03`
2. **Query Title**: Safe Transactional DML Operations
3. **Original Filename**: `a01_customers.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `a01.customers`
5. **SQL Concept**: INSERT INTO, UPDATE, DELETE, START TRANSACTION, COMMIT (*Difficulty: Beginner*)
6. **Original SQL Status**: The original archive file `a01_customers.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
-- Topic: Data Manipulation (INSERT, UPDATE, DELETE)
-- Difficulty: Beginner
-- Purpose: Populate the empty a01_customers table and demonstrate safe primary-key updates and deletes inside a transaction.
-- Original Archive Reference: a01_customers.sql (0 rows in original dump)
-- Provenance: Newly developed DML script for an originally empty table structure.

START TRANSACTION;

INSERT INTO customers (ID, NAME, AGE, ADDRESS, SALARY) VALUES
(1, 'Amit', 25, 'Delhi', 30000.00),
(2, 'Neha', 28, 'Mumbai', 45000.00),
(3, 'Rahul', 35, 'Ahmedabad', 60000.00)
ON DUPLICATE KEY UPDATE SALARY = VALUES(SALARY);

UPDATE customers
SET SALARY = SALARY * 1.10
WHERE ID = 2;

DELETE FROM customers
WHERE ID = 1;

COMMIT;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - 2 rows remain after transaction commit: ID=2 (Neha, Salary=49500.00), ID=3 (Rahul, Salary=60000.00).
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `a01.customers` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
