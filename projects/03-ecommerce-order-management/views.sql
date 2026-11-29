-- =============================================================================
-- Project 03: E-Commerce Order and Delivery Management - Analytical Views
-- =============================================================================

USE proj03_ecommerce_orders;

-- 1. Platform Revenue & Fulfillment Summary View (uses immutable historical price snapshots)
CREATE OR REPLACE VIEW vw_platform_fulfillment_summary AS
SELECT
    o.platform,
    o.status AS order_status,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity) AS total_units,
    SUM(oi.price * oi.quantity) AS gross_revenue
FROM orders AS o
LEFT JOIN order_items AS oi ON o.order_id = oi.order_id
GROUP BY o.platform, o.status;

-- 2. Catalog vs Historical Order Snapshot Price Variance View
-- Demonstrates why order_items retains historical price alongside product_id FK
CREATE OR REPLACE VIEW vw_product_catalog_vs_snapshot AS
SELECT
    p.product_id,
    p.product_name AS catalog_product_name,
    p.unit_price AS current_catalog_price,
    COUNT(oi.item_id) AS orders_containing_product,
    COALESCE(SUM(oi.quantity), 0) AS total_units_ordered,
    COALESCE(SUM(oi.price * oi.quantity), 0.00) AS historical_snapshot_revenue,
    COALESCE(SUM(p.unit_price * oi.quantity), 0.00) AS repriced_at_current_catalog,
    COALESCE(SUM((p.unit_price - oi.price) * oi.quantity), 0.00) AS price_drift_variance
FROM products AS p
LEFT JOIN order_items AS oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, p.unit_price;

-- 3. Cross-Table Order vs Delivery Status Desynchronization View (on a06 staging tables)
CREATE OR REPLACE VIEW vw_order_delivery_status_conflicts AS
SELECT
    o.order_id,
    o.customer_id,
    o.platform,
    o.order_date,
    o.status AS order_header_status,
    d.delivery_id,
    d.delivery_status AS delivery_tracker_status,
    CASE
        WHEN o.status IS NULL THEN 'MISSING_ORDER_STATUS'
        WHEN o.status = 'Cancelled' AND d.delivery_status = 'Delivered' THEN 'CRITICAL: CANCELLED_ORDER_DELIVERED'
        WHEN o.status = 'Delivered' AND d.delivery_status <> 'Delivered' THEN 'PREMATURE_ORDER_COMPLETION'
        ELSE 'STATUS_MISMATCH'
    END AS conflict_severity
FROM a06_orders_staging AS o
LEFT JOIN a06_deliveries_staging AS d ON o.order_id = d.order_id
WHERE
    d.delivery_id IS NULL
    OR COALESCE(o.status, 'NULL') <> COALESCE(d.delivery_status, 'NULL');
