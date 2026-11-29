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
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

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
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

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
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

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
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
