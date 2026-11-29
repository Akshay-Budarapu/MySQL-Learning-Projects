-- =============================================================================
-- Project 05: Comprehensive Functional & Behavioral Test Suite (10 Assertions)
-- Tests gross sales, discounts, net revenue, COGS, net profit, category margins,
-- sales rep leaderboards, running totals, NULL-safe store_sales, and procedure.
-- =============================================================================

USE proj05_sales_analytics;

-- P05_T01: Verify portfolio unit-economics totals (Gross=387800, Discount=18900,
-- NetRev=368900, COGS=280000, NetProfit=88900)
SELECT
    'P05_T01' AS test_id,
    '05-sales-data-analysis' AS project,
    'Verify portfolio gross sales (387800.00), COGS (280000.00), and net profit (88900.00)' AS description,
    '387800.00|280000.00|88900.00' AS expected_result,
    CONCAT(ROUND(SUM(gross_sales_amount), 2), '|', ROUND(SUM(total_cogs), 2), '|', ROUND(SUM(net_profit), 2))
        AS actual_result,
    CASE
        WHEN
            SUM(gross_sales_amount) = 387800.00 AND SUM(total_cogs) = 280000.00 AND SUM(net_profit) = 88900.00
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM vw_sales_unit_economics;

-- P05_T02: Verify Electronics leads in absolute net profit (Rs. 50,000.00 on Rs. 231,000.00 net revenue)
SELECT
    'P05_T02' AS test_id,
    '05-sales-data-analysis' AS project,
    'Verify Electronics category generates 50000.00 net profit (21.65% margin)' AS description,
    '50000.00|21.65' AS expected_result,
    CONCAT(ROUND(SUM(net_profit), 2), '|', ROUND(SUM(net_profit) * 100.0 / SUM(net_revenue), 2)) AS actual_result,
    CASE
        WHEN
            SUM(net_profit) = 50000.00 AND ROUND(SUM(net_profit) * 100.0 / SUM(net_revenue), 2) = 21.65
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM vw_sales_unit_economics WHERE Product_Category = 'Electronics';

-- P05_T03: Verify Clothing leads in net profit margin percentage (38.02% = 18400.00 / 48400.00)
SELECT
    'P05_T03' AS test_id,
    '05-sales-data-analysis' AS project,
    'Verify Clothing category achieves highest net margin percentage (38.02%)' AS description,
    '18400.00|38.02' AS expected_result,
    CONCAT(ROUND(SUM(net_profit), 2), '|', ROUND(SUM(net_profit) * 100.0 / SUM(net_revenue), 2)) AS actual_result,
    CASE
        WHEN
            SUM(net_profit) = 18400.00 AND ROUND(SUM(net_profit) * 100.0 / SUM(net_revenue), 2) = 38.02
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM vw_sales_unit_economics WHERE Product_Category = 'Clothing';

-- P05_T04: Verify Furniture unit economics (Net Revenue = 89500.00, COGS = 69000.00, Net Profit = 20500.00)
SELECT
    'P05_T04' AS test_id,
    '05-sales-data-analysis' AS project,
    'Verify Furniture category generates 20500.00 net profit (22.91% margin)' AS description,
    '20500.00|22.91' AS expected_result,
    CONCAT(ROUND(SUM(net_profit), 2), '|', ROUND(SUM(net_profit) * 100.0 / SUM(net_revenue), 2)) AS actual_result,
    CASE
        WHEN
            SUM(net_profit) = 20500.00 AND ROUND(SUM(net_profit) * 100.0 / SUM(net_revenue), 2) = 22.91
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM vw_sales_unit_economics WHERE Product_Category = 'Furniture';

-- P05_T05: Verify top sales representative (Rahul: 3 deals, 174000.00 gross, 37200.00 net profit)
SELECT
    'P05_T05' AS test_id,
    '05-sales-data-analysis' AS project,
    'Verify Rahul is top sales representative with 37200.00 net profit' AS description,
    '3|174000.00|37200.00' AS expected_result,
    CONCAT(COUNT(*), '|', ROUND(SUM(gross_sales_amount), 2), '|', ROUND(SUM(net_profit), 2)) AS actual_result,
    CASE
        WHEN COUNT(*) = 3 AND SUM(gross_sales_amount) = 174000.00 AND SUM(net_profit) = 37200.00 THEN 'PASS' ELSE 'FAIL'
    END AS status
FROM vw_sales_unit_economics WHERE Sales_Rep = 'Rahul';

-- P05_T06: Verify Online vs Offline channel split
-- (Online = 4 txns / 57500.00 profit; Offline = 4 txns / 25400.00 profit)
SELECT
    'P05_T06' AS test_id,
    '05-sales-data-analysis' AS project,
    'Verify Online channel generates 57500.00 net profit across 4 transactions' AS description,
    '4|57500.00' AS expected_result,
    CONCAT(COUNT(*), '|', ROUND(SUM(net_profit), 2)) AS actual_result,
    CASE WHEN COUNT(*) = 4 AND SUM(net_profit) = 57500.00 THEN 'PASS' ELSE 'FAIL' END AS status
FROM vw_sales_unit_economics WHERE Sales_Channel = 'Online';

-- P05_T07: Verify NULL-safe store_sales net revenue equals Rs. 202,000.00 across 8 orders
SELECT
    'P05_T07' AS test_id,
    '05-sales-data-analysis' AS project,
    'Verify COALESCE(discount, 0) yields 202000.00 net revenue on store_sales' AS description,
    '202000.00' AS expected_result,
    CAST(ROUND(SUM(order_amount - COALESCE(discount, 0.00)), 2) AS CHAR) AS actual_result,
    CASE WHEN SUM(order_amount - COALESCE(discount, 0.00)) = 202000.00 THEN 'PASS' ELSE 'FAIL' END AS status
FROM store_sales;

-- P05_T08: Verify Gold loyalty tier leads store_sales net revenue (Rs. 78,000.00 across 3 orders)
SELECT
    'P05_T08' AS test_id,
    '05-sales-data-analysis' AS project,
    'Verify Gold loyalty tier generates 78000.00 net revenue across 3 orders' AS description,
    '3|78000.00' AS expected_result,
    CONCAT(COUNT(*), '|', ROUND(SUM(order_amount - COALESCE(discount, 0.00)), 2)) AS actual_result,
    CASE WHEN COUNT(*) = 3 AND SUM(order_amount - COALESCE(discount, 0.00)) = 78000.00 THEN 'PASS' ELSE 'FAIL' END
        AS status
FROM store_sales WHERE loyalty_status = 'Gold';

-- P05_T09: Verify products catalog valuation across 19 items (Rs. 10,803,500.00)
SELECT
    'P05_T09' AS test_id,
    '05-sales-data-analysis' AS project,
    'Verify 19 products in catalog have total inventory valuation of 3607000.00' AS description,
    '19|3607000.00' AS expected_result,
    CONCAT(COUNT(*), '|', ROUND(SUM(cost * in_stock), 2)) AS actual_result,
    CASE WHEN COUNT(*) = 19 AND SUM(cost * in_stock) = 3607000.00 THEN 'PASS' ELSE 'FAIL' END AS status
FROM products;

-- P05_T10: Behavioral Test of sp_evaluate_sales_rep_promotions(25000.00)
-- At threshold 25000.00, 4 reps qualify: Rahul (45000), Priya (30000), Sneha (70000), Anjali (25000)
CALL sp_evaluate_sales_rep_promotions(25000.00);
SELECT
    'P05_T10' AS test_id,
    '05-sales-data-analysis' AS project,
    'Behavioral test: sp_evaluate_sales_rep_promotions(25000) marks 4 employees Promotion Eligible' AS description,
    '4' AS expected_result,
    CAST(COUNT(*) AS CHAR) AS actual_result,
    CASE WHEN COUNT(*) = 4 THEN 'PASS' ELSE 'FAIL' END AS status
FROM employee_sales WHERE performance_status = 'Promotion Eligible';
-- Restore baseline performance_status (only emp_id 3 and 6 were Promotion Eligible, others NULL)
UPDATE employee_sales SET performance_status = CASE WHEN emp_id IN (3, 6) THEN 'Promotion Eligible' END;
