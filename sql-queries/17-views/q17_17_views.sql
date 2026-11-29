-- Topic: Database Views (CREATE OR REPLACE VIEW)
-- Difficulty: Advanced
-- Purpose: Create a reusable executive KPI view by brand and article_type.
-- This replicates the 'Book1' Product Analysis sheet from Book2.xlsm.
-- Original Archive Reference: myntra_order_master.sql (4,807 rows)
-- Provenance: Newly developed supplementary view verified against myntra_order_master.

CREATE OR REPLACE VIEW vw_myntra_brand_category_kpis AS
SELECT
    brand,
    article_type,
    COUNT(*) AS total_order_lines,
    SUM(CASE WHEN order_status = 'C' THEN 1 ELSE 0 END) AS completed_lines,
    SUM(CASE WHEN order_status = 'F' THEN 1 ELSE 0 END) AS failed_lines,
    SUM(CASE WHEN order_status = 'RTO' THEN 1 ELSE 0 END) AS rto_lines,
    ROUND(SUM(total_mrp), 2) AS gross_mrp_value,
    ROUND(SUM(final_amount), 2) AS total_customer_paid,
    ROUND(SUM(seller_price), 2) AS total_seller_price,
    ROUND(SUM(gt_charges), 2) AS total_gt_charges,
    ROUND(AVG(final_amount), 2) AS avg_selling_price
FROM myntra_order_master
GROUP BY brand, article_type;
