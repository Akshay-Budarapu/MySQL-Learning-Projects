-- Module 01: Database Fundamentals - Practical Examples
-- Target: MySQL 8.0+

-- 1. Inspect current MySQL server version and default storage engine
SELECT VERSION() AS mysql_version, @@default_storage_engine AS storage_engine;

-- 2. Create a disposable practice schema to inspect tables, rows, and columns
CREATE DATABASE IF NOT EXISTS mod01_fundamentals
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE mod01_fundamentals;

-- 3. Example based on original archive file: a01_products.sql
CREATE TABLE IF NOT EXISTS products (
    product_id INT NOT NULL,
    product_name VARCHAR(50) DEFAULT NULL,
    cost INT DEFAULT NULL,
    in_stock INT DEFAULT NULL,
    PRIMARY KEY (product_id)
) ENGINE=InnoDB;

INSERT INTO products (product_id, product_name, cost, in_stock) VALUES
(1, 'Laptop', 55000, 10),
(2, 'Smartphone', 30000, 25),
(3, 'Headphones', 2100, 50)
ON DUPLICATE KEY UPDATE cost = VALUES(cost), in_stock = VALUES(in_stock);

-- 4. Query all rows and calculate total inventory value per product
SELECT
    product_id,
    product_name,
    cost,
    in_stock,
    (cost * in_stock) AS total_inventory_value
FROM products;
