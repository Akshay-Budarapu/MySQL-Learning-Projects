-- Topic: Database & Schema Discovery
-- Difficulty: Beginner
-- Purpose: Inspect available databases, select the active schema, and inspect table metadata.
-- Original Archive Reference: a01_products.sql (Database: a01, Table: products)
-- Provenance: Newly developed query exercise on original table structure.

SHOW DATABASES;  -- noqa: PRS
USE a01;
SHOW TABLES;
DESCRIBE products;

SELECT
    product_id,
    product_name,
    cost,
    in_stock,
    (cost * in_stock) AS total_stock_value
FROM products
ORDER BY total_stock_value DESC
LIMIT 5;
