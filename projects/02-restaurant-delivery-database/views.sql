-- =============================================================================
-- Project 02: Restaurant and Food Delivery Database - Analytical Views
-- =============================================================================

USE proj02_restaurant_delivery;

-- 1. Reconciled Order Ledger View (comparing header total_amount vs line-item net sum)
CREATE OR REPLACE VIEW vw_reconciled_orders AS  -- noqa: PRS
WITH cte_line_totals AS (
    SELECT
        order_id,
        COUNT(*) AS line_item_count,
        SUM(quantity) AS total_units,
        SUM(quantity * price) AS gross_items_amount,
        SUM(COALESCE(discount, 0.00)) AS total_discount_amount,
        SUM((quantity * price) - COALESCE(discount, 0.00)) AS computed_net_amount
    FROM order_items
    GROUP BY order_id
)
SELECT
    o.order_id,
    o.order_date,
    c.customer_id,
    c.name AS customer_name,
    c.city AS customer_city,
    r.restaurant_id,
    r.name AS restaurant_name,
    r.cuisine,
    o.delivery_partner_id,
    COALESCE(dp.name, '[Unassigned]') AS delivery_partner_name,
    o.total_amount AS header_total_amount,
    COALESCE(lt.computed_net_amount, 0.00) AS line_items_net_amount,
    COALESCE(o.total_amount, lt.computed_net_amount, 0.00) AS effective_order_revenue,
    CASE
        WHEN o.total_amount IS NULL AND lt.computed_net_amount IS NOT NULL THEN 'IMPUTED_FROM_ITEMS'
        WHEN o.total_amount IS NULL AND lt.computed_net_amount IS NULL     THEN 'MISSING_HEADER_AND_ITEMS'
        WHEN o.total_amount = lt.computed_net_amount                      THEN 'EXACT_MATCH'
        ELSE 'HEADER_LINE_VARIANCE'
    END AS billing_audit_status
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN restaurants r ON o.restaurant_id = r.restaurant_id
LEFT JOIN delivery_partners dp ON o.delivery_partner_id = dp.partner_id
LEFT JOIN cte_line_totals lt ON o.order_id = lt.order_id;
