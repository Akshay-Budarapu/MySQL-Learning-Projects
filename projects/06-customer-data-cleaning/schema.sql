-- =============================================================================
-- Project 06: Data Cleaning and Bank Customer Churn Analysis - Production Schema
-- Target: MySQL 8.0.44+ (InnoDB, utf8mb4_0900_ai_ci)
-- Self-contained schema including raw staging tables, cleaned target tables,
-- and the customer_records churn analytics table (fixing W-06 from Audit).
-- =============================================================================

CREATE DATABASE IF NOT EXISTS proj06_data_cleaning_churn
CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE proj06_data_cleaning_churn;

DROP TABLE IF EXISTS cleandata_cleaned;
DROP TABLE IF EXISTS cleandata_staging;
DROP TABLE IF EXISTS users_cleaned;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS employees_record_cleaned;
DROP TABLE IF EXISTS employees_record;
DROP TABLE IF EXISTS employee_records_cleaned;
DROP TABLE IF EXISTS employee_records;
DROP TABLE IF EXISTS customer_records;

-- 1. Raw Dirty Table 1: employee_records (from zero_employee_records.sql - 20 rows, no PK, 13 duplicates)
CREATE TABLE employee_records (
    emp_id INT DEFAULT NULL,
    emp_name VARCHAR(50) DEFAULT NULL,
    department VARCHAR(30) DEFAULT NULL,
    city VARCHAR(30) DEFAULT NULL,
    salary INT DEFAULT NULL,
    joining_date DATE DEFAULT NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 2. Cleaned Target Table 1: employee_records_cleaned (enforces PK and UNIQUE business key)
CREATE TABLE employee_records_cleaned (
    emp_id INT NOT NULL,
    emp_name VARCHAR(50) NOT NULL,
    department VARCHAR(30) NOT NULL,
    city VARCHAR(30) NOT NULL,
    salary DECIMAL(10, 2) NOT NULL,
    joining_date DATE NOT NULL,
    PRIMARY KEY (emp_id),
    UNIQUE KEY uq_emp_business_key (emp_name, department, city, salary, joining_date),
    CONSTRAINT chk_emp_rec_clean_salary CHECK (salary > 0)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 3. Raw Dirty Table 2: employees_record (from zero_employees_record.sql - 8 rows with domain typo & negative phones)
CREATE TABLE employees_record (
    emp_id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) DEFAULT NULL,
    phone VARCHAR(20) DEFAULT NULL,
    department VARCHAR(50) DEFAULT NULL,
    salary DECIMAL(10, 2) DEFAULT 12000.00,
    manager_id INT DEFAULT NULL,
    hire_date DATE DEFAULT NULL,
    PRIMARY KEY (emp_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 4. Cleaned Target Table 2: employees_record_cleaned
CREATE TABLE employees_record_cleaned (
    emp_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone VARCHAR(20) DEFAULT NULL,
    department VARCHAR(50) NOT NULL,
    salary DECIMAL(10, 2) NOT NULL,
    is_default_placeholder_salary TINYINT(1) NOT NULL DEFAULT 0,
    manager_id INT DEFAULT NULL,
    hire_date DATE NOT NULL,
    PRIMARY KEY (emp_id),
    UNIQUE KEY uq_emp_rec_clean_email (email)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 5. Raw Dirty Table 3: users (from a06_users.sql - 6 rows with duplicate emails)
CREATE TABLE users (
    user_id INT NOT NULL,
    email VARCHAR(100) DEFAULT NULL,
    PRIMARY KEY (user_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 6. Cleaned Target Table 3: users_cleaned
CREATE TABLE users_cleaned (
    user_id INT NOT NULL,
    email VARCHAR(100) NOT NULL,
    PRIMARY KEY (user_id),
    UNIQUE KEY uq_users_cleaned_email (email)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 7. Raw Dirty Table 4: cleandata_staging (Synthetic public replacement for zero_cleandata.sql)
CREATE TABLE cleandata_staging (
    Name TEXT,
    Gender TEXT,
    Relative TEXT,
    Address TEXT,
    AgeStart DOUBLE DEFAULT NULL,
    AgeEnd INT DEFAULT NULL,
    HeightStart DOUBLE DEFAULT NULL,
    HeightEnd DOUBLE DEFAULT NULL,
    Built TEXT,
    Date TEXT,
    Dist TEXT,
    State TEXT
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 8. Bank Customer Churn Table: customer_records (from zero_customer_records.sql - upgraded with PK)
CREATE TABLE customer_records (
    RowNumber INT NOT NULL,
    CustomerId INT NOT NULL,
    Surname VARCHAR(80) NOT NULL,
    CreditScore INT NOT NULL,
    Geography VARCHAR(40) NOT NULL,
    Gender VARCHAR(20) NOT NULL,
    Age INT NOT NULL,
    Tenure INT NOT NULL,
    Balance DECIMAL(12, 2) NOT NULL,
    NumOfProducts INT NOT NULL,
    HasCrCard TINYINT(1) NOT NULL,
    IsActiveMember TINYINT(1) NOT NULL,
    EstimatedSalary DECIMAL(12, 2) NOT NULL,
    Exited TINYINT(1) NOT NULL,
    Complain TINYINT(1) NOT NULL,
    Satisfaction_score INT NOT NULL,
    card_type VARCHAR(20) NOT NULL,
    Point_Earned INT NOT NULL,
    PRIMARY KEY (CustomerId),
    CONSTRAINT chk_customer_records_credit CHECK (CreditScore BETWEEN 300 AND 900)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
