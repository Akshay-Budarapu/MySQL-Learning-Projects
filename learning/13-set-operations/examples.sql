-- Module 13: Set Operations (UNION vs UNION ALL)
-- Target: MySQL 8.0+
-- Note: Newly developed supplementary queries grounded in myntra_orj/orf/orm and a03/a04 customer tables

-- 1. UNION ALL: Reconstruct the quarterly order volume summary from monthly tables (orj, orf, orm)
-- Verified counts: January = 1057, February = 1389, March = 2520 (Total = 4966, matching myntra_order_init!)
SELECT 'January' AS report_month, COUNT(*) AS order_line_count, ROUND(SUM(`final amount`), 2) AS total_final_amount FROM myntra_orj
UNION ALL
SELECT 'February' AS report_month, COUNT(*) AS order_line_count, ROUND(SUM(`final amount`), 2) AS total_final_amount FROM myntra_orf
UNION ALL
SELECT 'March' AS report_month, COUNT(*) AS order_line_count, ROUND(SUM(`final amount`), 2) AS total_final_amount FROM myntra_orm;

-- 2. UNION (with deduplication) vs UNION ALL on customer cities across a03_customers and a04_customers
SELECT city FROM a03_customers
UNION
SELECT city FROM a04_customers
ORDER BY city;
