-- Module 04: Database and Table Creation - Safe DDL Walkthrough
-- Target: MySQL 8.0+

-- 1. Create and select a disposable sandbox database
CREATE DATABASE IF NOT EXISTS mod04_sandbox_db
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
SHOW DATABASES LIKE 'mod04_%';
USE mod04_sandbox_db;

-- 2. Create table based on a01_employee.sql (which originally lacked a PRIMARY KEY)
DROP TABLE IF EXISTS employee_draft;
CREATE TABLE employee_draft (
    emp_id INT NOT NULL,
    emp_name VARCHAR(50) DEFAULT NULL,
    age INT DEFAULT NULL,
    salary INT DEFAULT NULL,
    department VARCHAR(30) DEFAULT NULL
) ENGINE=InnoDB;

-- 3. Inspect structure
SHOW TABLES;
DESCRIBE employee_draft;
SHOW CREATE TABLE employee_draft;

-- 4. Use ALTER TABLE to upgrade schema quality (add PRIMARY KEY, change salary to DECIMAL, add hire_date)
ALTER TABLE employee_draft
    ADD PRIMARY KEY (emp_id),
    MODIFY COLUMN emp_name VARCHAR(50) NOT NULL,
    MODIFY COLUMN salary DECIMAL(10, 2) NOT NULL DEFAULT 30000.00,
    ADD COLUMN hire_date DATE DEFAULT '2024-01-01';

-- 5. Rename table to a clean production name
DROP TABLE IF EXISTS employees_clean;
RENAME TABLE employee_draft TO employees_clean;
DESCRIBE employees_clean;

-- 6. Insert disposable test rows, then safely demonstrate TRUNCATE vs DROP on the disposable table
INSERT INTO employees_clean (emp_id, emp_name, age, salary, department, hire_date) VALUES
(101, 'Amit', 25, 30000.00, 'HR', '2023-06-01'),
(102, 'Neha', 28, 45000.00, 'Finance', '2022-04-15');

SELECT COUNT(*) AS rows_before_truncate FROM employees_clean;

-- TRUNCATE removes all rows but keeps the table structure intact
TRUNCATE TABLE employees_clean;
SELECT COUNT(*) AS rows_after_truncate FROM employees_clean;

-- DROP TABLE removes both data and structure from the disposable database
DROP TABLE employees_clean;
DROP DATABASE mod04_sandbox_db;
