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
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 2. Master Products Catalog Table (Normalized master entity)
CREATE TABLE products (
    product_id INT NOT NULL AUTO_INCREMENT,
    product_name VARCHAR(50) NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (product_id),
    UNIQUE KEY uq_products_name (product_name),
    CONSTRAINT chk_products_price_pos CHECK (unit_price > 0)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 3. Delivery Partners Table (from a05_delivery_partners.sql)
CREATE TABLE delivery_partners (
    partner_id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL,
    rating DECIMAL(2, 1) DEFAULT NULL,
    PRIMARY KEY (partner_id),
    CONSTRAINT chk_dp_rating CHECK (rating IS NULL OR (rating >= 0.0 AND rating <= 5.0))
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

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
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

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
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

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
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 7. Audit Staging Tables from a03 (inactive customer & NULL customer_id order audit)
CREATE TABLE a03_customers_staging (
    customer_id INT NOT NULL PRIMARY KEY,
    customer_name VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,
    phone VARCHAR(15) DEFAULT NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE a03_orders_staging (
    order_id INT NOT NULL PRIMARY KEY,
    order_date DATE NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    customer_id INT DEFAULT NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 8. Audit Staging Tables from a06 (cross-table order vs delivery status conflict audit)
CREATE TABLE a06_orders_staging (
    order_id INT NOT NULL PRIMARY KEY,
    customer_id INT NOT NULL,
    platform VARCHAR(20) NOT NULL,
    order_date DATE NOT NULL,
    status VARCHAR(20) DEFAULT NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE a06_deliveries_staging (
    delivery_id INT NOT NULL PRIMARY KEY,
    order_id INT NOT NULL,
    partner_id INT DEFAULT NULL,
    delivery_status VARCHAR(20) DEFAULT NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
