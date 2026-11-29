-- =============================================================================
-- Project 03: E-Commerce Order and Delivery Management - Analytical Queries
-- =============================================================================

USE proj03_ecommerce_orders;

-- Section 1: Platform & Status Revenue Breakdown (Swiggy vs Zomato)
SELECT * FROM vw_platform_fulfillment_summary ORDER BY platform ASC, gross_revenue DESC;  -- noqa: AM04

-- Section 2: Master Product Catalog Performance & Historical Snapshot Comparison
-- Shows multiple orders per product and un-ordered catalog items (Fries, product_id = 5)
SELECT * FROM vw_product_catalog_vs_snapshot ORDER BY historical_snapshot_revenue DESC, product_id ASC;  -- noqa: AM04

-- Section 3: Inactive Customers Audit (NOT EXISTS vs NOT IN with NULL customer_ids on a03)
SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    c.phone
FROM a03_customers_staging AS c
WHERE
    NOT EXISTS (
        SELECT 1
        FROM a03_orders_staging AS o
        WHERE o.customer_id = c.customer_id
    )
ORDER BY c.customer_id;

-- Section 4: Orphan Order Audit in a03_orders_staging (customer_id IS NULL)
SELECT
    order_id,
    order_date,
    amount,
    customer_id
FROM a03_orders_staging
WHERE customer_id IS NULL
ORDER BY order_id;

-- Section 5: Cross-Table Status Desynchronization Audit (a06 orders vs deliveries)
SELECT * FROM vw_order_delivery_status_conflicts ORDER BY order_id;  -- noqa: AM04
