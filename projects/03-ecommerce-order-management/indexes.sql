-- =============================================================================
-- Project 03: E-Commerce Order and Delivery Management - Indexing Strategy
-- =============================================================================

USE proj03_ecommerce_orders;

-- 1. Composite index on orders(platform, status, order_date) for platform SLA & revenue reporting
CREATE INDEX idx_orders_platform_status ON orders (platform, status, order_date);

-- 2. Covering index on order_items(product_id, quantity, price) for product performance & price variance analysis
CREATE INDEX idx_order_items_product_price ON order_items (product_id, quantity, price);

-- 3. Index on a03_orders_staging(customer_id) to accelerate NOT EXISTS / LEFT JOIN anti-joins
CREATE INDEX idx_a03_orders_customer ON a03_orders_staging (customer_id);
