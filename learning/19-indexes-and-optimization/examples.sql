-- Module 19: Indexes and Query Optimization (EXPLAIN & Sargable Queries)
-- Target: MySQL 8.0+
-- Note: Every index added below has a documented analytical purpose on myntra_order_master and zero_customer_records

-- 1. Add purposeful Primary Key and Secondary Indexes to myntra_order_master
-- Purpose of pk_order_line_id: Uniquely identifies each order line and provides InnoDB clustered index organization
-- Purpose of idx_created_on: Supports sargable date-range filtering
-- Purpose of idx_month_status_brand: Composite covering index for monthly status & brand rollup reports
/*
ALTER TABLE myntra_order_master
    MODIFY COLUMN order_line_id BIGINT NOT NULL,
    ADD PRIMARY KEY (order_line_id),
    ADD INDEX idx_created_on (created_on),
    ADD INDEX idx_month_status_brand (order_month, order_status, brand(30), final_amount);
*/

-- 2. Compare Non-Sargable vs Sargable Date Filtering with EXPLAIN
-- Anti-pattern (Non-Sargable - prevents index range scan on created_on):
EXPLAIN
SELECT COUNT(*), SUM(final_amount)
FROM myntra_order_master
WHERE YEAR(created_on) = 2026 AND MONTH(created_on) = 3;

-- Best Practice (Sargable - enables index range scan on idx_created_on):
EXPLAIN
SELECT COUNT(*), SUM(final_amount)
FROM myntra_order_master
WHERE created_on >= '2026-03-01 00:00:00'
  AND created_on <  '2026-04-01 00:00:00';
