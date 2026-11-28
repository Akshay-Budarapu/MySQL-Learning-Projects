-- =============================================================================
-- Project 06: Data Cleaning and Bank Customer Churn Analysis - Indexing Strategy
-- =============================================================================

USE proj06_data_cleaning_churn;

-- 1. Composite covering index for geographic & active-member churn cohort rollups
CREATE INDEX idx_cust_geo_active_exited ON customer_records (Geography, IsActiveMember, Exited, Balance, CreditScore);

-- 2. Composite index for product-depth and card_type churn analysis
CREATE INDEX idx_cust_prod_card_exited ON customer_records (NumOfProducts, card_type, Exited);
