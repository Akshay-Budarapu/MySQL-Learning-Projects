-- Module 07: Data Manipulation (DML) - Safe INSERT, UPDATE, DELETE & Transactions
-- Target: MySQL 8.0+

CREATE DATABASE IF NOT EXISTS mod07_dml;
USE mod07_dml;

-- Populate a practice copy of a01_customers.sql (which was empty in the original dump)
CREATE TABLE customers (
    ID INT NOT NULL,
    NAME VARCHAR(20) NOT NULL,
    AGE INT NOT NULL,
    ADDRESS CHAR(25) DEFAULT NULL,
    SALARY DECIMAL(18, 2) DEFAULT NULL,
    PRIMARY KEY (ID)
) ENGINE=InnoDB;

-- 1. Single-row INSERT
INSERT INTO customers (ID, NAME, AGE, ADDRESS, SALARY)
VALUES (1, 'Amit', 25, 'Delhi', 30000.00);

-- 2. Multi-row INSERT
INSERT INTO customers (ID, NAME, AGE, ADDRESS, SALARY) VALUES
(2, 'Neha', 28, 'Mumbai', 45000.00),
(3, 'Rahul', 35, 'Ahmedabad', 60000.00),
(4, 'Priya', 30, 'Surat', 50000.00),
(5, 'Kiran', 26, 'Pune', 28000.00);

-- 3. Safe UPDATE inside a transaction (verify with SELECT first)
START TRANSACTION;
SELECT ID, NAME, SALARY FROM customers WHERE ID = 5;
UPDATE customers SET SALARY = 32000.00, ADDRESS = 'Bangalore' WHERE ID = 5;
SELECT ID, NAME, ADDRESS, SALARY FROM customers WHERE ID = 5;
COMMIT;

-- 4. Upsert with ON DUPLICATE KEY UPDATE (safer than REPLACE INTO)
INSERT INTO customers (ID, NAME, AGE, ADDRESS, SALARY)
VALUES (3, 'Rahul', 36, 'Ahmedabad', 65000.00)
ON DUPLICATE KEY UPDATE AGE = VALUES(AGE), SALARY = VALUES(SALARY);

-- 5. Safe DELETE with primary key WHERE condition
DELETE FROM customers WHERE ID = 1;

SELECT * FROM customers ORDER BY ID;
DROP DATABASE mod07_dml;
