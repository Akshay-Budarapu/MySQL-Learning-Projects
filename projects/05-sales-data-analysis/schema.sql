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
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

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
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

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
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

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
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
