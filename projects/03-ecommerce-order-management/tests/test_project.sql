-- =============================================================================
-- Project 03: Comprehensive Functional & Behavioral Test Suite (10 Assertions)
-- Tests product_id FK normalization, historical price snapshot preservation,
-- multiple orders per product, unused catalog items, cascading deliveries,
-- trg_deliveries_sync_order_status trigger, and a03/a06 audits.
-- =============================================================================

USE proj03_ecommerce_orders;

-- P03_T01: Verify platform delivered revenue equals Rs. 2,790.00 (Zomato 1440 + Swiggy 1350)
SELECT
    'P03_T01' AS test_id,
    '03-ecommerce-order-management' AS project,
    'Verify total delivered revenue across Zomato and Swiggy equals 2790.00' AS description,
    '2790.00' AS expected_result,
    CAST(ROUND(SUM(gross_revenue), 2) AS CHAR) AS actual_result,
    CASE WHEN ROUND(SUM(gross_revenue), 2) = 2790.00 THEN 'PASS' ELSE 'FAIL' END AS status
FROM vw_platform_fulfillment_summary WHERE order_status = 'Delivered';

-- P03_T02: Verify 100% of order_items reference valid product_id keys in products
SELECT
    'P03_T02' AS test_id,
    '03-ecommerce-order-management' AS project,
    'Verify zero orphan product_id references in order_items' AS description,
    '0' AS expected_result,
    CAST(COUNT(*) AS CHAR) AS actual_result,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM order_items AS oi LEFT JOIN products AS p ON oi.product_id = p.product_id WHERE p.product_id IS NULL;

-- P03_T03: Verify multiple orders per product (Pizza product_id = 1 appears in 5 orders for 8 units = Rs. 2,000.00)
SELECT
    'P03_T03' AS test_id,
    '03-ecommerce-order-management' AS project,
    'Verify Pizza (product_id=1) aggregates 5 orders and 8 units totaling 2000.00' AS description,
    '5|8|2000.00' AS expected_result,
    CONCAT(orders_containing_product, '|', total_units_ordered, '|', ROUND(historical_snapshot_revenue, 2))
        AS actual_result,
    CASE
        WHEN
            orders_containing_product = 5 AND total_units_ordered = 8 AND historical_snapshot_revenue = 2000.00
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM vw_product_catalog_vs_snapshot WHERE product_id = 1;

-- P03_T04: Verify catalog product with zero orders is preserved in catalog view (Fries, product_id = 5)
SELECT
    'P03_T04' AS test_id,
    '03-ecommerce-order-management' AS project,
    'Verify un-ordered catalog product Fries (product_id=5) shows 0 units and 0.00 revenue' AS description,
    '0' AS expected_result,
    CAST(total_units_ordered AS CHAR) AS actual_result,
    CASE WHEN total_units_ordered = 0 AND historical_snapshot_revenue = 0.00 THEN 'PASS' ELSE 'FAIL' END AS status
FROM vw_product_catalog_vs_snapshot WHERE product_id = 5;

-- P03_T05: Behavioral Test of Historical Price Preservation when Catalog Price Changes
-- Increase Pizza (product_id = 1) catalog price from 250.00 to 280.00.
-- The +30.00 per-unit change affects 8 ordered units (+240.00 total drift).
CALL sp_update_catalog_product_price(1, 280.00);
SELECT
    'P03_T05' AS test_id,
    '03-ecommerce-order-management' AS project,
    'Behavioral test: catalog price update preserves historical 2000.00 snapshot revenue while recording +240.00 drift'
        AS description,
    '2000.00|2240.00|240.00' AS expected_result,
    CONCAT(
        ROUND(historical_snapshot_revenue, 2),
        '|',
        ROUND(repriced_at_current_catalog, 2),
        '|',
        ROUND(price_drift_variance, 2)
    ) AS actual_result,
    CASE
        WHEN
            historical_snapshot_revenue = 2000.00
            AND repriced_at_current_catalog = 2240.00
            AND price_drift_variance = 240.00
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM vw_product_catalog_vs_snapshot WHERE product_id = 1;
-- Restore baseline catalog price
CALL sp_update_catalog_product_price(1, 250.00);

-- P03_T06: Behavioral Test of AFTER UPDATE Trigger (trg_deliveries_sync_order_status)
-- Update delivery_id = 2 (order_id = 102) from 'Pending' to 'Delivered' and verify orders.status syncs automatically
UPDATE deliveries SET delivery_status = 'Delivered' WHERE delivery_id = 2;
SELECT
    'P03_T06' AS test_id,
    '03-ecommerce-order-management' AS project,
    'Behavioral test: trg_deliveries_sync_order_status updates orders.status when deliveries updates' AS description,
    'Delivered' AS expected_result,
    status AS actual_result,
    CASE WHEN status = 'Delivered' THEN 'PASS' ELSE 'FAIL' END AS status
FROM orders WHERE order_id = 102;
-- Restore baseline delivery status
UPDATE deliveries SET delivery_status = 'Pending' WHERE delivery_id = 2;

-- P03_T07: Verify 3 inactive customers in a03_customers_staging via NOT EXISTS
SELECT
    'P03_T07' AS test_id,
    '03-ecommerce-order-management' AS project,
    'Verify NOT EXISTS finds 3 inactive customers in a03 despite NULL customer_ids' AS description,
    '3' AS expected_result,
    CAST(COUNT(*) AS CHAR) AS actual_result,
    CASE WHEN COUNT(*) = 3 THEN 'PASS' ELSE 'FAIL' END AS status
FROM a03_customers_staging AS c
WHERE NOT EXISTS (SELECT 1 FROM a03_orders_staging AS o WHERE o.customer_id = c.customer_id);

-- P03_T08: Verify 2 orphan orders with NULL customer_id in a03_orders_staging (orders 105, 107 = Rs. 6,000.00)
SELECT
    'P03_T08' AS test_id,
    '03-ecommerce-order-management' AS project,
    'Verify 2 guest/orphan orders in a03_orders_staging total 6000.00' AS description,
    '2|6000.00' AS expected_result,
    CONCAT(COUNT(*), '|', ROUND(SUM(amount), 2)) AS actual_result,
    CASE WHEN COUNT(*) = 2 AND ROUND(SUM(amount), 2) = 6000.00 THEN 'PASS' ELSE 'FAIL' END AS status
FROM a03_orders_staging WHERE customer_id IS NULL;

-- P03_T09: Verify 3 cross-table status conflicts in a06 staging (orders 106, 110, 115)
SELECT
    'P03_T09' AS test_id,
    '03-ecommerce-order-management' AS project,
    'Verify vw_order_delivery_status_conflicts flags 3 desynchronized orders in a06' AS description,
    '3' AS expected_result,
    CAST(COUNT(*) AS CHAR) AS actual_result,
    CASE WHEN COUNT(*) = 3 THEN 'PASS' ELSE 'FAIL' END AS status
FROM vw_order_delivery_status_conflicts;

-- P03_T10: Verify critical conflict classification on order_id = 110 (Cancelled order marked Delivered)
SELECT
    'P03_T10' AS test_id,
    '03-ecommerce-order-management' AS project,
    'Verify order_id 110 is classified as CRITICAL: CANCELLED_ORDER_DELIVERED' AS description,
    'CRITICAL: CANCELLED_ORDER_DELIVERED' AS expected_result,
    conflict_severity AS actual_result,
    CASE WHEN conflict_severity = 'CRITICAL: CANCELLED_ORDER_DELIVERED' THEN 'PASS' ELSE 'FAIL' END AS status
FROM vw_order_delivery_status_conflicts WHERE order_id = 110;
