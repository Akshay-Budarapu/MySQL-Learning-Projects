-- =============================================================================
-- Project 02: Restaurant and Food Delivery Database - Indexing Strategy
-- =============================================================================

USE proj02_restaurant_delivery;

-- 1. Index on orders(order_date, restaurant_id) for chronological restaurant revenue queries
CREATE INDEX idx_orders_date_restaurant ON orders (order_date, restaurant_id, total_amount);

-- 2. Index on restaurants(city, cuisine, rating) for regional cuisine leaderboards
CREATE INDEX idx_restaurants_city_cuisine ON restaurants (city, cuisine, rating);

-- 3. Covering index on order_items(order_id, quantity, price, discount) to compute line-item rollups inside the index
CREATE INDEX idx_order_items_covering ON order_items (order_id, quantity, price, discount);
