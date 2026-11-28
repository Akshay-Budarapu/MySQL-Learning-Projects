-- Module 22: Advanced MySQL Concepts (Views, Temporary Tables, Generated Columns, JSON)
-- Target: MySQL 8.0+

CREATE DATABASE IF NOT EXISTS mod22_advanced;
USE mod22_advanced;

-- 1. Table with VIRTUAL and STORED Generated Columns + JSON metadata column
CREATE TABLE smart_orders (
    order_id INT NOT NULL PRIMARY KEY,
    total_mrp DECIMAL(10, 2) NOT NULL,
    final_amount DECIMAL(10, 2) NOT NULL,
    seller_price DECIMAL(10, 2) NOT NULL,
    gt_charges DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    discount_amount DECIMAL(10, 2) GENERATED ALWAYS AS (total_mrp - final_amount) VIRTUAL,
    discount_pct DECIMAL(5, 2) GENERATED ALWAYS AS (ROUND((total_mrp - final_amount) * 100.0 / NULLIF(total_mrp, 0), 2)) VIRTUAL,
    net_profit DECIMAL(10, 2) GENERATED ALWAYS AS (final_amount - seller_price - gt_charges) STORED,
    attributes_json JSON DEFAULT NULL
) ENGINE=InnoDB;

INSERT INTO smart_orders (order_id, total_mrp, final_amount, seller_price, gt_charges, attributes_json) VALUES
(1001, 1399.00, 449.00, 280.00, 65.00, JSON_OBJECT('courier', 'flipkartlogistics', 'size', 'M', 'fragile', false)),
(1002, 1999.00, 799.00, 450.00, 80.00, JSON_OBJECT('courier', 'delhivery', 'size', 'L', 'fragile', false));

-- 2. Create a View exposing computed KPIs and extracted JSON attributes
CREATE OR REPLACE VIEW vw_smart_order_summary AS
SELECT
    order_id,
    total_mrp,
    final_amount,
    discount_amount,
    discount_pct,
    net_profit,
    JSON_UNQUOTE(JSON_EXTRACT(attributes_json, '$.courier')) AS courier_partner,
    JSON_UNQUOTE(JSON_EXTRACT(attributes_json, '$.size')) AS garment_size
FROM smart_orders;

SELECT * FROM vw_smart_order_summary;

DROP DATABASE mod22_advanced;
