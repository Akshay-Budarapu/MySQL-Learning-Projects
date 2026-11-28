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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 3. Normalized Hierarchy Departments Table (from a06_dept.sql)
CREATE TABLE dept_hierarchy (
    dept_id INT NOT NULL,
    dept_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (dept_id),
    UNIQUE KEY uq_dept_hierarchy_name (dept_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 6. Salary Audit Log Table (populated automatically by AFTER UPDATE trigger)
CREATE TABLE salary_audit_log (
    audit_id INT NOT NULL AUTO_INCREMENT,
    emp_id INT NOT NULL,
    old_salary DECIMAL(10, 2) NOT NULL,
    new_salary DECIMAL(10, 2) NOT NULL,
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (audit_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- =============================================================================
-- Project 02: Restaurant and Food Delivery Database - Production Schema
-- Target: MySQL 8.0.44+ (InnoDB, utf8mb4_0900_ai_ci)
-- Upgrades raw a02_*.sql dumps with explicit FOREIGN KEY and CHECK constraints
-- =============================================================================

CREATE DATABASE IF NOT EXISTS proj02_restaurant_delivery
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE proj02_restaurant_delivery;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS menu_items;
DROP TABLE IF EXISTS delivery_partners;
DROP TABLE IF EXISTS restaurants;
DROP TABLE IF EXISTS customers;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Customers Table (with self-referencing referral_id FOREIGN KEY)
CREATE TABLE customers (
    customer_id INT NOT NULL,
    name VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,
    phone VARCHAR(15) DEFAULT NULL,
    signup_date DATE DEFAULT NULL,
    referral_id INT DEFAULT NULL,
    PRIMARY KEY (customer_id),
    CONSTRAINT fk_customers_referral
        FOREIGN KEY (referral_id) REFERENCES customers (customer_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 2. Restaurants Table
CREATE TABLE restaurants (
    restaurant_id INT NOT NULL,
    name VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,
    rating DECIMAL(2, 1) DEFAULT NULL,
    cuisine VARCHAR(50) NOT NULL,
    opening_date DATE DEFAULT NULL,
    PRIMARY KEY (restaurant_id),
    CONSTRAINT chk_restaurants_rating CHECK (rating IS NULL OR (rating >= 0.0 AND rating <= 5.0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 3. Menu Items Table
CREATE TABLE menu_items (
    item_id INT NOT NULL,
    restaurant_id INT NOT NULL,
    item_name VARCHAR(50) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    category VARCHAR(50) NOT NULL,
    availability VARCHAR(10) DEFAULT NULL,
    PRIMARY KEY (item_id),
    CONSTRAINT chk_menu_items_price CHECK (price > 0),
    CONSTRAINT fk_menu_items_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES restaurants (restaurant_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 4. Delivery Partners Table
CREATE TABLE delivery_partners (
    partner_id INT NOT NULL,
    name VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,
    rating DECIMAL(2, 1) DEFAULT NULL,
    joining_date DATE DEFAULT NULL,
    vehicle_type VARCHAR(20) NOT NULL,
    PRIMARY KEY (partner_id),
    CONSTRAINT chk_partners_rating CHECK (rating IS NULL OR (rating >= 0.0 AND rating <= 5.0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 5. Orders Table
CREATE TABLE orders (
    order_id INT NOT NULL,
    customer_id INT NOT NULL,
    restaurant_id INT NOT NULL,
    order_date DATE DEFAULT NULL,
    total_amount DECIMAL(10, 2) DEFAULT NULL,
    delivery_partner_id INT DEFAULT NULL,
    PRIMARY KEY (order_id),
    CONSTRAINT chk_orders_total_nonneg CHECK (total_amount IS NULL OR total_amount >= 0),
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_orders_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES restaurants (restaurant_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_orders_delivery_partner
        FOREIGN KEY (delivery_partner_id) REFERENCES delivery_partners (partner_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 6. Order Items Junction Table
CREATE TABLE order_items (
    order_item_id INT NOT NULL,
    order_id INT NOT NULL,
    item_id INT NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    discount DECIMAL(10, 2) DEFAULT NULL,
    PRIMARY KEY (order_item_id),
    CONSTRAINT chk_order_items_qty CHECK (quantity > 0),
    CONSTRAINT chk_order_items_price CHECK (price >= 0),
    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id) REFERENCES orders (order_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_order_items_menu_item
        FOREIGN KEY (item_id) REFERENCES menu_items (item_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- =============================================================================
-- Project 03: E-Commerce Order and Delivery Management - Production Schema
-- Target: MySQL 8.0.44+ (InnoDB, utf8mb4_0900_ai_ci)
-- Implements Hybrid Catalog Architecture (Approach A + B):
--   1. Normalized products catalog (product_id PK, product_name, unit_price).
--   2. order_items enforces product_id FOREIGN KEY (ON DELETE RESTRICT ON UPDATE CASCADE)
--      while retaining product_name and price as immutable historical transaction
--      snapshots at the moment of order placement.
-- =============================================================================

CREATE DATABASE IF NOT EXISTS proj03_ecommerce_orders
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE proj03_ecommerce_orders;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS a06_deliveries_staging;
DROP TABLE IF EXISTS a06_orders_staging;
DROP TABLE IF EXISTS a03_orders_staging;
DROP TABLE IF EXISTS a03_customers_staging;
DROP TABLE IF EXISTS deliveries;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS delivery_partners;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Customers Table (from a05_customers.sql)
CREATE TABLE customers (
    customer_id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL,
    phone VARCHAR(15) DEFAULT NULL,
    city VARCHAR(50) NOT NULL,
    PRIMARY KEY (customer_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 2. Master Products Catalog Table (Normalized master entity)
CREATE TABLE products (
    product_id INT NOT NULL AUTO_INCREMENT,
    product_name VARCHAR(50) NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (product_id),
    UNIQUE KEY uq_products_name (product_name),
    CONSTRAINT chk_products_price_pos CHECK (unit_price > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 3. Delivery Partners Table (from a05_delivery_partners.sql)
CREATE TABLE delivery_partners (
    partner_id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL,
    rating DECIMAL(2, 1) DEFAULT NULL,
    PRIMARY KEY (partner_id),
    CONSTRAINT chk_dp_rating CHECK (rating IS NULL OR (rating >= 0.0 AND rating <= 5.0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 4. Orders Table (from a05_orders.sql with ON DELETE CASCADE ON UPDATE CASCADE)
CREATE TABLE orders (
    order_id INT NOT NULL,
    customer_id INT NOT NULL,
    platform VARCHAR(20) NOT NULL,
    order_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL,
    PRIMARY KEY (order_id),
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 5. Order Items Table (Hybrid Normalized FK + Historical Checkout Snapshot)
--    - product_id enforces referential integrity to products(product_id) with ON DELETE RESTRICT
--      so catalog products with order history cannot be accidentally deleted.
--    - product_name and price store the immutable historical snapshot at purchase time
--      so future catalog price changes never alter historical invoice totals.
CREATE TABLE order_items (
    item_id INT NOT NULL,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    product_name VARCHAR(50) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    quantity INT NOT NULL,
    PRIMARY KEY (item_id),
    CONSTRAINT chk_oi_qty_pos CHECK (quantity > 0),
    CONSTRAINT chk_oi_price_pos CHECK (price > 0),
    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id) REFERENCES orders (order_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_order_items_product
        FOREIGN KEY (product_id) REFERENCES products (product_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 6. Deliveries Table (from a05_deliveries.sql with ON DELETE CASCADE & ON DELETE SET NULL)
CREATE TABLE deliveries (
    delivery_id INT NOT NULL,
    order_id INT NOT NULL,
    partner_id INT DEFAULT NULL,
    delivery_status VARCHAR(20) NOT NULL,
    PRIMARY KEY (delivery_id),
    CONSTRAINT fk_deliveries_order
        FOREIGN KEY (order_id) REFERENCES orders (order_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_deliveries_partner
        FOREIGN KEY (partner_id) REFERENCES delivery_partners (partner_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 7. Audit Staging Tables from a03 (inactive customer & NULL customer_id order audit)
CREATE TABLE a03_customers_staging (
    customer_id INT NOT NULL PRIMARY KEY,
    customer_name VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,
    phone VARCHAR(15) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE a03_orders_staging (
    order_id INT NOT NULL PRIMARY KEY,
    order_date DATE NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    customer_id INT DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 8. Audit Staging Tables from a06 (cross-table order vs delivery status conflict audit)
CREATE TABLE a06_orders_staging (
    order_id INT NOT NULL PRIMARY KEY,
    customer_id INT NOT NULL,
    platform VARCHAR(20) NOT NULL,
    order_date DATE NOT NULL,
    status VARCHAR(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE a06_deliveries_staging (
    delivery_id INT NOT NULL PRIMARY KEY,
    order_id INT NOT NULL,
    partner_id INT DEFAULT NULL,
    delivery_status VARCHAR(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- =============================================================================
-- Project 04: Banking and Transaction Management - Production & Audit Schema
-- Target: MySQL 8.0.44+ (InnoDB, utf8mb4_0900_ai_ci)
--Separates raw un-constrained transactions (preserving orphan merchant_id = 204
-- for audit diagnosis) from the reconciled FK-enforced banking ledger.
-- =============================================================================

CREATE DATABASE IF NOT EXISTS proj04_banking_ledger
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE proj04_banking_ledger;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS transactions_raw_staging;
DROP TABLE IF EXISTS merchants_raw_staging;
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS merchants;
DROP TABLE IF EXISTS accounts;
DROP TABLE IF EXISTS customer;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Customer KYC Table (from a04_customer.sql)
CREATE TABLE customer (
    customer_id INT NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    kyc_status VARCHAR(20) NOT NULL,
    PRIMARY KEY (customer_id),
    CONSTRAINT chk_customer_kyc CHECK (kyc_status IN ('Verified', 'Pending', 'Rejected'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 2. Bank Accounts Table (from a04_accounts.sql)
CREATE TABLE accounts (
    account_id INT NOT NULL,
    customer_id INT NOT NULL,
    account_type VARCHAR(20) NOT NULL,
    balance DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (account_id),
    CONSTRAINT chk_accounts_type CHECK (account_type IN ('Savings', 'Current')),
    CONSTRAINT chk_accounts_balance_nonneg CHECK (balance >= 0.00),
    CONSTRAINT fk_accounts_customer
        FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 3. Raw Staging Tables (preserving the exact a04_merchants & a04_transactions orphan defect)
CREATE TABLE merchants_raw_staging (
    merchant_id INT NOT NULL PRIMARY KEY,
    merchant_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE transactions_raw_staging (
    transaction_id INT NOT NULL PRIMARY KEY,
    account_id INT NOT NULL,
    merchant_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    transaction_type VARCHAR(10) NOT NULL,
    payment_status VARCHAR(20) NOT NULL,
    transaction_date DATE NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 4. Reconciled Production Merchants Table (includes merchant_id = 204 so FK integrity holds)
CREATE TABLE merchants (
    merchant_id INT NOT NULL,
    merchant_name VARCHAR(100) NOT NULL,
    is_reconciled_placeholder TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (merchant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 5. Reconciled Production Transactions Table (with strict FOREIGN KEY & CHECK constraints)
CREATE TABLE transactions (
    transaction_id INT NOT NULL,
    account_id INT NOT NULL,
    merchant_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    transaction_type VARCHAR(10) NOT NULL,
    payment_status VARCHAR(20) NOT NULL,
    transaction_date DATE NOT NULL,
    PRIMARY KEY (transaction_id),
    CONSTRAINT chk_transactions_amount_pos CHECK (amount > 0.00),
    CONSTRAINT chk_transactions_type CHECK (transaction_type IN ('Debit', 'Credit')),
    CONSTRAINT chk_transactions_status CHECK (payment_status IN ('Success', 'Failed', 'Pending')),
    CONSTRAINT fk_transactions_account
        FOREIGN KEY (account_id) REFERENCES accounts (account_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_transactions_merchant
        FOREIGN KEY (merchant_id) REFERENCES merchants (merchant_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- =============================================================================
-- Project 05: Retail and Regional Sales Data Analysis - Production Schema
-- Target: MySQL 8.0.44+ (InnoDB, utf8mb4_0900_ai_ci)
-- Fixes missing PRIMARY KEY on store_sales and enforces positive CHECK rules
-- =============================================================================

CREATE DATABASE IF NOT EXISTS proj05_sales_analytics
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE proj05_sales_analytics;

DROP TABLE IF EXISTS employee_sales;
DROP TABLE IF EXISTS store_sales;
DROP TABLE IF EXISTS sales_data;
DROP TABLE IF EXISTS products;

-- 1. Products Catalog Table (from a01_products.sql)
CREATE TABLE products (
    product_id INT NOT NULL,
    product_name VARCHAR(50) NOT NULL,
    cost DECIMAL(10, 2) NOT NULL,
    in_stock INT NOT NULL DEFAULT 0,
    PRIMARY KEY (product_id),
    CONSTRAINT chk_products_cost_pos CHECK (cost > 0),
    CONSTRAINT chk_products_stock_nonneg CHECK (in_stock >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 2. Regional Sales Data Table (from zero_sales_data.sql)
CREATE TABLE sales_data (
    Sale_ID INT NOT NULL,
    Sale_Date DATE NOT NULL,
    Region VARCHAR(20) NOT NULL,
    Sales_Rep VARCHAR(30) NOT NULL,
    Product_Category VARCHAR(30) NOT NULL,
    Quantity_Sold INT NOT NULL,
    Unit_Price DECIMAL(10, 2) NOT NULL,
    Unit_Cost DECIMAL(10, 2) NOT NULL,
    Sales_Amount DECIMAL(10, 2) NOT NULL,
    Discount DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    Customer_Type VARCHAR(20) NOT NULL,
    Payment_Method VARCHAR(20) NOT NULL,
    Sales_Channel VARCHAR(20) NOT NULL,
    PRIMARY KEY (Sale_ID),
    CONSTRAINT chk_sd_qty_pos CHECK (Quantity_Sold > 0),
    CONSTRAINT chk_sd_price_pos CHECK (Unit_Price >= Unit_Cost AND Unit_Cost > 0),
    CONSTRAINT chk_sd_amount_pos CHECK (Sales_Amount > 0),
    CONSTRAINT chk_sd_discount_nonneg CHECK (Discount >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 3. Store Sales Table (from a01_store_sales.sql - upgraded with PRIMARY KEY & DECIMAL)
CREATE TABLE store_sales (
    order_id INT NOT NULL,
    customer_name VARCHAR(50) NOT NULL,
    product_category VARCHAR(30) NOT NULL,
    order_amount DECIMAL(10, 2) NOT NULL,
    quantity INT NOT NULL,
    order_year INT NOT NULL,
    region VARCHAR(20) NOT NULL,
    discount DECIMAL(10, 2) DEFAULT NULL,
    loyalty_status VARCHAR(20) NOT NULL,
    PRIMARY KEY (order_id),
    CONSTRAINT chk_ss_amount_pos CHECK (order_amount > 0),
    CONSTRAINT chk_ss_qty_pos CHECK (quantity > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 4. Employee Sales Incentive Table (from a01_employee_sales.sql)
CREATE TABLE employee_sales (
    emp_id INT NOT NULL,
    emp_name VARCHAR(50) NOT NULL,
    department VARCHAR(30) NOT NULL,
    sales_amount DECIMAL(10, 2) NOT NULL,
    quantity_sold INT NOT NULL,
    joining_year INT NOT NULL,
    region VARCHAR(20) NOT NULL,
    incentive DECIMAL(10, 2) DEFAULT 0.00,
    performance_status VARCHAR(20) DEFAULT NULL,
    PRIMARY KEY (emp_id),
    CONSTRAINT chk_es_sales_pos CHECK (sales_amount >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 5. Raw Dirty Table 3: users (from a06_users.sql - 6 rows with duplicate emails)
CREATE TABLE users (
    user_id INT NOT NULL,
    email VARCHAR(100) DEFAULT NULL,
    PRIMARY KEY (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 6. Cleaned Target Table 3: users_cleaned
CREATE TABLE users_cleaned (
    user_id INT NOT NULL,
    email VARCHAR(100) NOT NULL,
    PRIMARY KEY (user_id),
    UNIQUE KEY uq_users_cleaned_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- =============================================================================
-- Project 07: E-Commerce Order, Returns and Payment Reconciliation - Schema
-- Target: MySQL 8.0.44+ (InnoDB, utf8mb4_0900_ai_ci)
-- Normalized 4-table marketplace reconciliation warehouse
-- =============================================================================

CREATE DATABASE IF NOT EXISTS proj07_ecommerce_reconciliation
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE proj07_ecommerce_reconciliation;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS pg_settlement_ledger;
DROP TABLE IF EXISTS returns_report;
DROP TABLE IF EXISTS non_order_settlements;
DROP TABLE IF EXISTS order_master;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Master Order Table (Normalized & typed version of myntra.order_master)
CREATE TABLE order_master (
    order_line_id BIGINT NOT NULL,
    order_release_id BIGINT NOT NULL,
    seller_id INT NOT NULL,
    warehouse_id INT NOT NULL,
    store_order_id VARCHAR(40) NOT NULL,
    seller_order_id VARCHAR(64) NOT NULL,
    created_on DATETIME NOT NULL,
    order_month VARCHAR(20) NOT NULL,
    style_id INT NOT NULL,
    seller_sku_code VARCHAR(50) NOT NULL,
    sku_id INT NOT NULL,
    myntra_sku_code VARCHAR(50) NOT NULL,
    size VARCHAR(15) NOT NULL,
    brand VARCHAR(50) NOT NULL,
    style_name VARCHAR(150) NOT NULL,
    article_type VARCHAR(50) NOT NULL,
    order_status VARCHAR(10) NOT NULL,
    courier_code VARCHAR(50) DEFAULT NULL,
    order_tracking_number VARCHAR(50) DEFAULT NULL,
    packed_on DATETIME DEFAULT NULL,
    shipped_on DATETIME DEFAULT NULL,
    delivered_on DATETIME DEFAULT NULL,
    cancelled_on DATETIME DEFAULT NULL,
    return_creation_date DATETIME DEFAULT NULL,
    final_amount DECIMAL(10, 2) NOT NULL,
    total_mrp DECIMAL(10, 2) NOT NULL,
    discount DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    discount_percentage DECIMAL(5, 2) DEFAULT NULL,
    city VARCHAR(60) DEFAULT NULL,
    state VARCHAR(60) DEFAULT NULL,
    zipcode INT DEFAULT NULL,
    gt_charges DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    seller_price DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    profit DECIMAL(10, 2) DEFAULT NULL,
    PRIMARY KEY (order_line_id),
    CONSTRAINT chk_om_final_amount CHECK (final_amount >= 0.00),
    CONSTRAINT chk_om_mrp CHECK (total_mrp >= final_amount),
    CONSTRAINT chk_om_status CHECK (order_status IN ('C', 'F', 'RTO'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 2. Returns & RTO Report Table (Normalized version of a06.rrm / MDirect_Returns_Report)
CREATE TABLE returns_report (
    return_row_id INT NOT NULL AUTO_INCREMENT,
    order_line_id BIGINT NOT NULL,
    order_id BIGINT NOT NULL,
    seller_id INT NOT NULL,
    myntra_sku_code VARCHAR(50) NOT NULL,
    seller_sku_code VARCHAR(50) NOT NULL,
    brand VARCHAR(50) NOT NULL,
    status VARCHAR(20) NOT NULL,
    return_reason VARCHAR(150) DEFAULT NULL,
    return_status VARCHAR(20) DEFAULT NULL,
    is_refunded TINYINT(1) NOT NULL DEFAULT 0,
    return_created_date DATE DEFAULT NULL,
    PRIMARY KEY (return_row_id),
    UNIQUE KEY uq_returns_order_line (order_line_id),
    CONSTRAINT chk_rr_status CHECK (status IN ('Return', 'RTO')),
    CONSTRAINT fk_rr_order_line
        FOREIGN KEY (order_line_id) REFERENCES order_master (order_line_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 3. Payment Gateway (PG) Forward & Reverse Settlement Ledger
CREATE TABLE pg_settlement_ledger (
    settlement_id INT NOT NULL AUTO_INCREMENT,
    report_month VARCHAR(20) NOT NULL,
    flow_type VARCHAR(15) NOT NULL,
    settlement_state VARCHAR(15) NOT NULL,
    order_release_id BIGINT NOT NULL,
    order_line_id BIGINT NOT NULL,
    sku_code VARCHAR(50) NOT NULL,
    invoice_number VARCHAR(50) DEFAULT NULL,
    seller_product_amount DECIMAL(10, 2) NOT NULL,
    igst_amount DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    tcs_amount DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    tds_amount DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    commission_deduction DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    logistics_deduction DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    net_settled_amount DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    bank_utr_no VARCHAR(60) DEFAULT NULL,
    PRIMARY KEY (settlement_id),
    CONSTRAINT chk_pg_flow CHECK (flow_type IN ('Forward', 'Reverse')),
    CONSTRAINT chk_pg_state CHECK (settlement_state IN ('Settled', 'Unsettled')),
    CONSTRAINT fk_pg_order_line
        FOREIGN KEY (order_line_id) REFERENCES order_master (order_line_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 4. Non-Order Settlement Ledger (Commercial Debit/Credit Notes PDN/PCN)
CREATE TABLE non_order_settlements (
    nos_id INT NOT NULL AUTO_INCREMENT,
    report_month VARCHAR(20) NOT NULL,
    seller_name VARCHAR(60) NOT NULL,
    settlement_amount DECIMAL(12, 2) NOT NULL,
    settlement_type VARCHAR(15) NOT NULL,
    utr VARCHAR(60) NOT NULL,
    invoice_ref VARCHAR(80) NOT NULL,
    settlement_date DATETIME NOT NULL,
    settlement_description VARCHAR(100) DEFAULT NULL,
    PRIMARY KEY (nos_id),
    CONSTRAINT chk_nos_type CHECK (settlement_type IN ('credit', 'debit'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
