-- Topic: Table Operations & Schema Improvement (DDL)
-- Difficulty: Beginner
-- Purpose: Upgrade an unconstrained table dump (a01_employee.sql).
-- Add a Primary Key, NOT NULL constraints, and a DECIMAL salary column.
-- Original Archive DDL:
--   CREATE TABLE `employee` (
--       `emp_id` int DEFAULT NULL,
--       `emp_name` varchar(50) DEFAULT NULL,
--       `age` int DEFAULT NULL,
--       `salary` int DEFAULT NULL,
--       `department` varchar(30) DEFAULT NULL
--   );
-- Provenance: Schema improvement preserving original column names and 5 rows.

CREATE TABLE IF NOT EXISTS employee_improved (
    emp_id INT NOT NULL,
    emp_name VARCHAR(50) NOT NULL,
    age SMALLINT DEFAULT NULL,
    salary DECIMAL(10, 2) NOT NULL,
    department VARCHAR(30) NOT NULL,
    PRIMARY KEY (emp_id),
    CONSTRAINT chk_emp_salary_pos CHECK (salary > 0)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
