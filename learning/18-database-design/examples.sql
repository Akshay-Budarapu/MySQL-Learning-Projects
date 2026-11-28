-- Module 18: Database Relationships & Normalization (1NF -> 2NF -> 3NF Refactoring)
-- Target: MySQL 8.0+
-- Demonstrates normalizing a01_es (which repeats Department_Name across 10,291 rows) into 3NF tables

CREATE DATABASE IF NOT EXISTS mod18_normalization;
USE mod18_normalization;

-- 1. 3NF Parent Table: departments
CREATE TABLE departments (
    department_code VARCHAR(10) NOT NULL,
    department_name VARCHAR(100) NOT NULL,
    PRIMARY KEY (department_code)
) ENGINE=InnoDB;

-- 2. 3NF Child Table: salary_records (references department_code via FOREIGN KEY)
CREATE TABLE salary_records (
    record_id INT NOT NULL AUTO_INCREMENT,
    department_code VARCHAR(10) NOT NULL,
    division VARCHAR(100) NOT NULL,
    gender CHAR(1) DEFAULT NULL,
    grade VARCHAR(15) DEFAULT NULL,
    base_salary DECIMAL(12, 2) NOT NULL,
    overtime_pay DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    longevity_pay DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    PRIMARY KEY (record_id),
    CONSTRAINT fk_salary_dept
        FOREIGN KEY (department_code) REFERENCES departments (department_code)
        ON UPDATE CASCADE
) ENGINE=InnoDB;

INSERT INTO departments (department_code, department_name) VALUES
('ABS', 'Alcohol Beverage Services'),
('POL', 'Department of Police');

INSERT INTO salary_records (department_code, division, gender, grade, base_salary, overtime_pay, longevity_pay) VALUES
('ABS', 'ABS 85 Administration', 'M', 'M2', 175873.00, 0.00, 0.00),
('ABS', 'ABS 85 Administration', 'F', 'M3', 136970.00, 0.00, 0.00),
('POL', 'MSB Communications Division', 'F', 'P4', 97859.00, 12450.50, 1500.00);

SELECT
    s.record_id,
    s.department_code,
    d.department_name,
    s.division,
    s.base_salary + s.overtime_pay + s.longevity_pay AS total_compensation
FROM salary_records s
INNER JOIN departments d ON s.department_code = d.department_code;

DROP DATABASE mod18_normalization;
