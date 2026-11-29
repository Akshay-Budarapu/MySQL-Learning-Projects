-- =============================================================================
-- Project 07: E-Commerce Order, Returns and Payment Reconciliation - Indexes
-- =============================================================================

USE proj07_ecommerce_reconciliation;

-- 1. Sargable datetime index on order_master(created_on) for date-range queries
CREATE INDEX idx_om_created_on ON order_master (created_on);

-- 2. Composite covering index for monthly status & revenue dashboards (Book2.xlsm Zone 1 & 2)
CREATE INDEX idx_om_month_status_amt ON order_master (order_month, order_status, final_amount, total_mrp);

-- 3. Composite index for brand & article_type profitability leaderboards (Book2.xlsm Zone 3 & 4)
CREATE INDEX idx_om_brand_article_amt ON order_master (brand, article_type, final_amount, seller_price, gt_charges);

-- 4. Composite index on pg_settlement_ledger(order_line_id, flow_type, settlement_state)
CREATE INDEX idx_pg_line_flow_state ON pg_settlement_ledger (
    order_line_id, flow_type, settlement_state, net_settled_amount
);
