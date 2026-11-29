-- Topic: Data Manipulation (INSERT, UPDATE, DELETE)
-- Difficulty: Beginner
-- Purpose: Populate the empty a01_customers table.
-- Demonstrate safe primary-key updates and deletes inside a transaction.
-- Original Archive Reference: a01_customers.sql (0 rows in original dump)
-- Provenance: Newly developed DML script for an originally empty table structure.

START TRANSACTION;

INSERT INTO customers (ID, NAME, AGE, ADDRESS, SALARY) VALUES
(1, 'Amit', 25, 'Delhi', 30000.00),
(2, 'Neha', 28, 'Mumbai', 45000.00),
(3, 'Rahul', 35, 'Ahmedabad', 60000.00)
ON DUPLICATE KEY UPDATE SALARY = VALUES (SALARY);

UPDATE customers
SET SALARY = SALARY * 1.10
WHERE ID = 2;

DELETE FROM customers
WHERE ID = 1;

COMMIT;
