-- Module 03: SQL Data Types - Practical Comparisons & Examples
-- Target: MySQL 8.0+

CREATE DATABASE IF NOT EXISTS mod03_datatypes
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE mod03_datatypes;

-- 1. Demonstrate well-typed table combining INT, BIGINT, DECIMAL, CHAR, VARCHAR, TEXT, DATE, TIME, DATETIME, TIMESTAMP, BOOLEAN, ENUM, and NULL
CREATE TABLE IF NOT EXISTS datatype_showcase (
    record_id INT NOT NULL AUTO_INCREMENT,
    marketplace_line_id BIGINT NOT NULL,          -- Exceeds 32-bit INT limit (e.g., 11018181072)
    country_code CHAR(2) NOT NULL DEFAULT 'IN',   -- Fixed 2-character ISO code
    customer_name VARCHAR(60) NOT NULL,           -- Variable-length name
    order_notes TEXT DEFAULT NULL,                -- Optional free-form notes
    unit_price DECIMAL(10, 2) NOT NULL,           -- Exact currency amount
    approx_score FLOAT DEFAULT NULL,              -- Approximate floating-point metric
    order_status ENUM('Pending', 'Packed', 'Shipped', 'Delivered', 'Cancelled') NOT NULL DEFAULT 'Pending',
    is_prepaid BOOLEAN NOT NULL DEFAULT TRUE,     -- Stored as TINYINT(1)
    order_date DATE NOT NULL,
    dispatch_cutoff TIME NOT NULL DEFAULT '18:00:00',
    delivered_at DATETIME DEFAULT NULL,           -- NULL until delivered
    last_updated TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (record_id)
) ENGINE=InnoDB;

INSERT INTO datatype_showcase
(marketplace_line_id, country_code, customer_name, order_notes, unit_price, approx_score, order_status, is_prepaid, order_date, delivered_at)
VALUES
(11018181072, 'IN', 'Kajal', 'Deliver before 6 PM', 449.50, 0.95, 'Delivered', TRUE, '2026-03-04', '2026-03-08 15:40:00'),
(11018181073, 'IN', 'Rahul', NULL, 299.00, 0.82, 'Pending', FALSE, '2026-03-05', NULL);

-- 2. Verify storage behavior and NULL handling
SELECT
    record_id,
    marketplace_line_id,
    country_code,
    customer_name,
    unit_price,
    order_status,
    is_prepaid,
    COALESCE(order_notes, '[No notes provided]') AS safe_notes,
    delivered_at IS NULL AS is_awaiting_delivery
FROM datatype_showcase;
