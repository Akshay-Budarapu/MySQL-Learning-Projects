-- =============================================================================
-- Project 01: Employee Management and Salary Analysis - Production Schema
-- Target: MySQL 8.0.44+ (InnoDB, utf8mb4_0900_ai_ci)
-- =============================================================================

CREATE DATABASE IF NOT EXISTS proj01_employee_analysis
CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE proj01_employee_analysis;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS salary_audit_log;
DROP TABLE IF EXISTS public_salary_benchmark;
DROP TABLE IF EXISTS emp_hierarchy;
DROP TABLE IF EXISTS dept_hierarchy;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Core Departments Table (from a06_departments.sql)
CREATE TABLE departments (
    dept_id INT NOT NULL,
    dept_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (dept_id),
    UNIQUE KEY uq_departments_name (dept_name)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 2. Employees Table (from a06_employees.sql - upgraded with PRIMARY KEY & CHECK)
-- Note: dept_id intentionally omits a strict FK so unmapped dept_id = 40 (rows 111, 112)
-- can be audited via LEFT JOIN as an intentional data-quality case study.
CREATE TABLE employees (
    emp_id INT NOT NULL,
    emp_name VARCHAR(50) NOT NULL,
    dept_id INT DEFAULT NULL,
    salary DECIMAL(10, 2) NOT NULL,
    hire_date DATE NOT NULL,
    PRIMARY KEY (emp_id),
    CONSTRAINT chk_employees_salary_pos CHECK (salary > 0)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 3. Normalized Hierarchy Departments Table (from a06_dept.sql)
CREATE TABLE dept_hierarchy (
    dept_id INT NOT NULL,
    dept_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (dept_id),
    UNIQUE KEY uq_dept_hierarchy_name (dept_name)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 4. Self-Referencing Employee Hierarchy Table (from a06_emp.sql)
CREATE TABLE emp_hierarchy (
    emp_id INT NOT NULL,
    emp_name VARCHAR(50) NOT NULL,
    salary DECIMAL(10, 2) NOT NULL,
    dept_id INT NOT NULL,
    manager_id INT DEFAULT NULL,
    email VARCHAR(100) NOT NULL,
    PRIMARY KEY (emp_id),
    UNIQUE KEY uq_emp_hierarchy_email (email),
    CONSTRAINT chk_emp_hierarchy_salary CHECK (salary > 0),
    CONSTRAINT fk_emp_hierarchy_dept
    FOREIGN KEY (dept_id) REFERENCES dept_hierarchy (dept_id)
    ON UPDATE CASCADE,
    CONSTRAINT fk_emp_hierarchy_manager
    FOREIGN KEY (manager_id) REFERENCES emp_hierarchy (emp_id)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 5. Public Sector Payroll Benchmark Subset (from a01_es.sql / a03_employee_salaries.sql)
-- Upgraded from TEXT/DOUBLE to VARCHAR/DECIMAL(12,2) with explicit surrogate PRIMARY KEY
CREATE TABLE public_salary_benchmark (
    benchmark_id INT NOT NULL AUTO_INCREMENT,
    department_code VARCHAR(15) NOT NULL,
    department_name VARCHAR(100) NOT NULL,
    division VARCHAR(120) NOT NULL,
    gender CHAR(1) DEFAULT NULL,
    base_salary DECIMAL(12, 2) NOT NULL,
    overtime_pay DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    longevity_pay DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    grade VARCHAR(20) NOT NULL,
    PRIMARY KEY (benchmark_id),
    CONSTRAINT chk_benchmark_base_salary CHECK (base_salary >= 0),
    CONSTRAINT chk_benchmark_overtime CHECK (overtime_pay >= 0),
    CONSTRAINT chk_benchmark_longevity CHECK (longevity_pay >= 0)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 6. Salary Audit Log Table (populated automatically by AFTER UPDATE trigger)
CREATE TABLE salary_audit_log (
    audit_id INT NOT NULL AUTO_INCREMENT,
    emp_id INT NOT NULL,
    old_salary DECIMAL(10, 2) NOT NULL,
    new_salary DECIMAL(10, 2) NOT NULL,
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (audit_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
