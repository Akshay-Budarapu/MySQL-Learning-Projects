-- Topic: Advanced SQL (Marketplace Order, Return & Settlement Reconciliation)
-- Difficulty: Advanced
-- Purpose: Reconcile March order lines (myntra_order_master) against March return/RTO logs (a06_rrm) by article_type.
-- Original Archive Reference: myntra_order_master.sql (4,807 rows) & a06_rrm.sql (951 rows)
-- Provenance: Newly developed portfolio analytical query verified against actual archive data.

WITH cte_march_orders AS (
    SELECT
        order_line_id,
        brand,
        article_type,
        size,
        order_status,
        final_amount,
        seller_price,
        gt_charges
    FROM myntra_order_master
    WHERE order_month = 'March'
),

cte_march_returns AS (
    SELECT
        order_line_id,
        status AS return_type,
        return_reason,
        return_status,
        is_refunded
    FROM a06_rrm
)

SELECT
    o.brand,
    o.article_type,
    COUNT(o.order_line_id) AS march_order_lines,
    ROUND(SUM(o.final_amount), 2) AS gross_march_sales,
    COUNT(r.order_line_id) AS matched_return_or_rto_lines,
    SUM(CASE WHEN r.return_type = 'Return' THEN 1 ELSE 0 END) AS customer_returns,
    SUM(CASE WHEN r.return_type = 'RTO' THEN 1 ELSE 0 END) AS courier_rto_count,
    ROUND(COUNT(r.order_line_id) * 100.0 / NULLIF(COUNT(o.order_line_id), 0), 2) AS combined_return_rto_rate_pct
FROM cte_march_orders AS o
LEFT JOIN cte_march_returns AS r ON o.order_line_id = r.order_line_id
GROUP BY o.brand, o.article_type
ORDER BY march_order_lines DESC;
