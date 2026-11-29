-- =============================================================================
-- Project 02: Restaurant and Food Delivery Database - Analytical Queries
-- =============================================================================

USE proj02_restaurant_delivery;

-- Section 1: Order Header vs Line-Item Billing Audit (Surfacing 7 NULL header totals)
SELECT
    order_id,
    order_date,
    customer_name,
    restaurant_name,
    header_total_amount,
    line_items_net_amount,
    effective_order_revenue,
    billing_audit_status
FROM vw_reconciled_orders
ORDER BY order_id;

-- Section 2: Cuisine & City Revenue Leaderboard (Recorded vs Reconciled Revenue)
SELECT
    r.city,
    r.cuisine,
    COUNT(DISTINCT r.restaurant_id) AS restaurant_count,
    COUNT(v.order_id) AS total_orders,
    SUM(COALESCE(v.header_total_amount, 0.00)) AS recorded_header_revenue,
    SUM(v.effective_order_revenue) AS reconciled_effective_revenue,
    ROUND(AVG(r.rating), 2) AS avg_restaurant_rating
FROM restaurants AS r
LEFT JOIN vw_reconciled_orders AS v ON r.restaurant_id = v.restaurant_id
GROUP BY r.city, r.cuisine
ORDER BY reconciled_effective_revenue DESC, r.city ASC;

-- Section 3: Customer Referral Network & Referred Revenue Attribution
SELECT
    referrer.customer_id AS referrer_id,
    referrer.name AS referrer_name,
    referrer.city AS referrer_city,
    COUNT(DISTINCT referred.customer_id) AS customers_referred,
    GROUP_CONCAT(DISTINCT referred.name ORDER BY referred.customer_id SEPARATOR ', ') AS referred_cohort,
    SUM(COALESCE(v.effective_order_revenue, 0.00)) AS referred_cohort_revenue
FROM customers AS referrer
INNER JOIN customers AS referred ON referrer.customer_id = referred.referral_id
LEFT JOIN vw_reconciled_orders AS v ON referred.customer_id = v.customer_id
GROUP BY referrer.customer_id, referrer.name, referrer.city
ORDER BY referred_cohort_revenue DESC;

-- Section 4: Unassigned Delivery Partner Audit & Fleet Vehicle Split
SELECT
    COALESCE(dp.vehicle_type, 'UNASSIGNED_ORDER') AS fleet_segment,
    COUNT(o.order_id) AS order_count,
    ROUND(COUNT(o.order_id) * 100.0 / (SELECT COUNT(*) FROM orders), 2) AS order_share_pct,
    ROUND(AVG(dp.rating), 2) AS avg_partner_rating
FROM orders AS o
LEFT JOIN delivery_partners AS dp ON o.delivery_partner_id = dp.partner_id
GROUP BY COALESCE(dp.vehicle_type, 'UNASSIGNED_ORDER')
ORDER BY order_count DESC;
