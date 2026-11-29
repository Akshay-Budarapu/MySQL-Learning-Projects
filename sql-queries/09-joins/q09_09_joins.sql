-- Topic: Relational Joins (INNER JOIN, LEFT JOIN, SELF JOIN)
-- Difficulty: Intermediate
-- Purpose: Combine restaurant orders with customer, restaurant, delivery partner, and calculated line-item totals.
-- Original Archive Reference: a02_orders.sql, a02_customers.sql, a02_restaurants.sql, a02_delivery_partners.sql
-- Provenance: Newly developed supplementary query verified against a02 tables.

SELECT
    o.order_id,
    o.order_date,
    c.name AS customer_name,
    r.name AS restaurant_name,
    r.cuisine,
    COALESCE(dp.name, '[Unassigned Partner]') AS delivery_partner,
    o.total_amount AS header_amount,
    COALESCE(SUM((oi.quantity * oi.price) - COALESCE(oi.discount, 0)), 0) AS line_items_net_amount
FROM a02_orders AS o
INNER JOIN a02_customers AS c ON o.customer_id = c.customer_id
INNER JOIN a02_restaurants AS r ON o.restaurant_id = r.restaurant_id
LEFT JOIN a02_delivery_partners AS dp ON o.delivery_partner_id = dp.partner_id
LEFT JOIN a02_order_items AS oi ON o.order_id = oi.order_id
GROUP BY
    o.order_id, o.order_date, c.name, r.name, r.cuisine, dp.name, o.total_amount
ORDER BY o.order_id;
