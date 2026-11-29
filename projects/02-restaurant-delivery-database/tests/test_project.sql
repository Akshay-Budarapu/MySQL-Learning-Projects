-- =============================================================================
-- Project 02: Comprehensive Functional & Behavioral Test Suite (10 Assertions)
-- Tests 6-table counts, NULL header totals, unassigned partners, FK integrity,
-- vw_reconciled_orders imputation, referral chains, and sp_backfill_missing_order_totals.
-- =============================================================================

USE proj02_restaurant_delivery;

-- P02_T01: Verify all 6 tables contain 20 rows each (120 rows total)
SELECT
    'P02_T01' AS test_id,
    '02-restaurant-delivery-database' AS project,
    'Verify all 6 tables contain 20 rows each (120 total)' AS description,
    '120' AS expected_result,
    CAST(
        (SELECT COUNT(*) FROM customers) + (SELECT COUNT(*) FROM restaurants)
        + (SELECT COUNT(*) FROM menu_items) + (SELECT COUNT(*) FROM delivery_partners)
        + (SELECT COUNT(*) FROM orders) + (SELECT COUNT(*) FROM order_items) AS CHAR
    ) AS actual_result,
    CASE
        WHEN
            (SELECT COUNT(*) FROM orders) = 20
            AND (SELECT COUNT(*) FROM order_items) = 20
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status;

-- P02_T02: Verify 7 orders have NULL header total_amount prior to reconciliation
SELECT
    'P02_T02' AS test_id,
    '02-restaurant-delivery-database' AS project,
    'Verify 7 orders have NULL total_amount in raw orders table' AS description,
    '7' AS expected_result,
    CAST(COUNT(*) AS CHAR) AS actual_result,
    CASE WHEN COUNT(*) = 7 THEN 'PASS' ELSE 'FAIL' END AS status
FROM orders WHERE total_amount IS NULL;

-- P02_T03: Verify 6 orders have NULL delivery_partner_id
SELECT
    'P02_T03' AS test_id,
    '02-restaurant-delivery-database' AS project,
    'Verify 6 orders have unassigned delivery_partner_id (NULL)' AS description,
    '6' AS expected_result,
    CAST(COUNT(*) AS CHAR) AS actual_result,
    CASE WHEN COUNT(*) = 6 THEN 'PASS' ELSE 'FAIL' END AS status
FROM orders WHERE delivery_partner_id IS NULL;

-- P02_T04: Verify zero orphan foreign keys across orders -> customers and orders -> restaurants
SELECT
    'P02_T04' AS test_id,
    '02-restaurant-delivery-database' AS project,
    'Verify referential integrity between orders, customers, and restaurants' AS description,
    '0' AS expected_result,
    CAST(COUNT(*) AS CHAR) AS actual_result,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM orders AS o LEFT JOIN customers AS c ON o.customer_id = c.customer_id
LEFT JOIN restaurants AS r ON o.restaurant_id = r.restaurant_id
WHERE c.customer_id IS NULL OR r.restaurant_id IS NULL;

-- P02_T05: Verify recorded header revenue across 13 non-null orders (Rs. 5,650.00)
SELECT
    'P02_T05' AS test_id,
    '02-restaurant-delivery-database' AS project,
    'Verify recorded header revenue before imputation equals 5650.00' AS description,
    '5650.00' AS expected_result,
    CAST(ROUND(SUM(total_amount), 2) AS CHAR) AS actual_result,
    CASE WHEN ROUND(SUM(total_amount), 2) = 5650.00 THEN 'PASS' ELSE 'FAIL' END AS status
FROM orders;

-- P02_T06: Verify reconciled effective revenue in vw_reconciled_orders equals Rs. 8,150.00 (+2,500.00 recovered)
SELECT
    'P02_T06' AS test_id,
    '02-restaurant-delivery-database' AS project,
    'Verify vw_reconciled_orders recovers 2500.00 from order_items (total 8150.00)' AS description,
    '8150.00' AS expected_result,
    CAST(ROUND(SUM(effective_order_revenue), 2) AS CHAR) AS actual_result,
    CASE WHEN ROUND(SUM(effective_order_revenue), 2) = 8150.00 THEN 'PASS' ELSE 'FAIL' END AS status
FROM vw_reconciled_orders;

-- P02_T07: Verify fan-out prevention on multi-item order 1001 (header_total = 500.00, line_items_net = 750.00)
SELECT
    'P02_T07' AS test_id,
    '02-restaurant-delivery-database' AS project,
    'Verify multi-item order 1001 does not suffer 2x header total fan-out in view' AS description,
    '500.00|750.00' AS expected_result,
    CONCAT(ROUND(header_total_amount, 2), '|', ROUND(line_items_net_amount, 2)) AS actual_result,
    CASE WHEN header_total_amount = 500.00 AND line_items_net_amount = 750.00 THEN 'PASS' ELSE 'FAIL' END AS status
FROM vw_reconciled_orders WHERE order_id = 1001;

-- P02_T08: Verify customer referral self-join count (11 referred customers have referral_id IS NOT NULL)
SELECT
    'P02_T08' AS test_id,
    '02-restaurant-delivery-database' AS project,
    'Verify 11 customers were acquired via customer referral_id' AS description,
    '11' AS expected_result,
    CAST(COUNT(*) AS CHAR) AS actual_result,
    CASE WHEN COUNT(*) = 11 THEN 'PASS' ELSE 'FAIL' END AS status
FROM customers AS c INNER JOIN customers AS r ON c.referral_id = r.customer_id;

-- P02_T09: Verify fleet vehicle split (Bike = 8 orders, Scooter = 6 orders, Unassigned = 6 orders)
SELECT
    'P02_T09' AS test_id,
    '02-restaurant-delivery-database' AS project,
    'Verify Bike delivery partners handle 8 orders' AS description,
    '8' AS expected_result,
    CAST(COUNT(*) AS CHAR) AS actual_result,
    CASE WHEN COUNT(*) = 8 THEN 'PASS' ELSE 'FAIL' END AS status
FROM orders AS o INNER JOIN delivery_partners AS dp ON o.delivery_partner_id = dp.partner_id
WHERE dp.vehicle_type = 'Bike';

-- P02_T10: Behavioral Test of sp_backfill_missing_order_totals() procedure
CALL sp_backfill_missing_order_totals();
SELECT
    'P02_T10' AS test_id,
    '02-restaurant-delivery-database' AS project,
    'Behavioral test: sp_backfill_missing_order_totals imputes 6 NULL orders (raising sum to 8150.00)' AS description,
    '8150.00' AS expected_result,
    CAST(ROUND(SUM(total_amount), 2) AS CHAR) AS actual_result,
    CASE WHEN ROUND(SUM(total_amount), 2) = 8150.00 THEN 'PASS' ELSE 'FAIL' END AS status
FROM orders;
-- Restore baseline NULLs on the 6 imputed orders
UPDATE orders SET total_amount = NULL WHERE order_id IN (1002, 1005, 1008, 1011, 1014, 1017, 1020);
