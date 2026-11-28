-- =============================================================================
-- Project 07: E-Commerce Order, Returns and Payment Reconciliation - Analysis
-- SQL Implementations of all 6 Analytical Zones in Book2.xlsm + PG Reconciliation
-- =============================================================================

USE proj07_ecommerce_reconciliation;

-- Zone 1 & 2: Monthly Order Volume, Realized Revenue & MoM Growth (LAG Window Function)
WITH cte_monthly AS (
    SELECT
        MONTH(created_on) AS month_num,
        order_month,
        COUNT(*) AS total_order_lines,
        SUM(CASE WHEN order_status = 'C'   THEN 1 ELSE 0 END) AS completed_lines,
        SUM(CASE WHEN order_status = 'F'   THEN 1 ELSE 0 END) AS failed_lines,
        SUM(CASE WHEN order_status = 'RTO' THEN 1 ELSE 0 END) AS rto_lines,
        ROUND(SUM(total_mrp), 2) AS total_mrp,
        ROUND(SUM(final_amount), 2) AS gross_customer_paid,
        ROUND(SUM(CASE WHEN order_status = 'C' THEN final_amount ELSE 0.00 END), 2) AS completed_revenue
    FROM order_master
    GROUP BY MONTH(created_on), order_month
)
SELECT
    order_month,
    total_order_lines,
    completed_lines,
    failed_lines,
    rto_lines,
    gross_customer_paid,
    completed_revenue,
    LAG(gross_customer_paid, 1) OVER (ORDER BY month_num) AS prev_month_gross,
    ROUND(
        (gross_customer_paid - LAG(gross_customer_paid, 1) OVER (ORDER BY month_num)) * 100.0
        / NULLIF(LAG(gross_customer_paid, 1) OVER (ORDER BY month_num), 0),
        2
    ) AS mom_growth_pct
FROM cte_monthly
ORDER BY month_num;

-- Zone 3 & 4: Brand & Article Type Revenue and Unit Margin Leaderboard
SELECT
    brand,
    article_type,
    COUNT(*) AS order_lines,
    ROUND(SUM(total_mrp), 2) AS gross_mrp,
    ROUND(SUM(customer_paid_amount), 2) AS total_customer_paid,
    ROUND(SUM(seller_price), 2) AS total_seller_price,
    ROUND(SUM(gt_charges), 2) AS total_gt_charges,
    ROUND(SUM(expected_unit_margin), 2) AS total_expected_margin
FROM vw_order_to_cash_reconciliation
GROUP BY brand, article_type
ORDER BY total_customer_paid DESC;

-- Zone 5: Return vs Courier RTO Rate by Category
SELECT
    article_type,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN return_or_rto_flag = 'Return' THEN 1 ELSE 0 END) AS customer_returns,
    SUM(CASE WHEN return_or_rto_flag = 'RTO'    THEN 1 ELSE 0 END) AS courier_rtos,
    ROUND(
        SUM(CASE WHEN return_or_rto_flag IN ('Return', 'RTO') THEN 1 ELSE 0 END) * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS combined_return_rto_rate_pct
FROM vw_order_to_cash_reconciliation
GROUP BY article_type
ORDER BY total_orders DESC;

-- Zone 6: Fulfillment SLA Turnaround Metrics (Packing Days, Transit Days, Order-to-Delivery Days)
SELECT
    order_month,
    COUNT(*) AS delivered_count,
    ROUND(AVG(packing_days), 2) AS avg_packing_days,
    ROUND(AVG(transit_days), 2) AS avg_transit_days,
    ROUND(AVG(order_to_delivery_days), 2) AS avg_order_to_delivery_days
FROM vw_order_to_cash_reconciliation
WHERE order_to_delivery_days IS NOT NULL
GROUP BY order_month
ORDER BY FIELD(order_month, 'January', 'February', 'March');

-- Section 7: Full Order-to-Cash Payment Gateway Reconciliation Audit
SELECT
    order_line_id,
    order_month,
    brand,
    article_type,
    order_status,
    customer_paid_amount,
    return_or_rto_flag,
    fw_settled_net,
    fw_unsettled_exposure,
    rv_settled_deduction,
    payment_reconciliation_status
FROM vw_order_to_cash_reconciliation
ORDER BY order_line_id;
