-- =============================================================================
-- Project 05: Retail and Regional Sales Data Analysis - Indexing Strategy
-- =============================================================================

USE proj05_sales_analytics;

-- 1. Composite index on sales_data(Sale_Date, Sale_ID) supporting chronological window frames
CREATE INDEX idx_sales_data_date_id ON sales_data (Sale_Date, Sale_ID);

-- 2. Composite index on sales_data(Product_Category, Region) for category-region rollups
CREATE INDEX idx_sales_data_cat_region ON sales_data (Product_Category, Region);

-- 3. Index on store_sales(loyalty_status, product_category)
CREATE INDEX idx_store_sales_loyalty_cat ON store_sales (loyalty_status, product_category);
