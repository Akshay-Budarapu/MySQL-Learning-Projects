-- Module 09: Aggregate Functions, GROUP BY, and HAVING
-- Target: MySQL 8.0+
-- Note: Newly developed supplementary query examples verified against a02_orders, a01_store_sales, and a01_es

-- 1. Demonstrate COUNT(*) vs COUNT(column) and AVG(col) vs AVG(COALESCE(col, 0)) on a02_orders
-- Verified result on a02_orders (20 rows):
-- total_orders = 20 | orders_with_amount = 13 | orders_with_partner = 14
SELECT
    COUNT(*) AS total_orders,
    COUNT(total_amount) AS orders_with_amount,
    COUNT(delivery_partner_id) AS orders_with_partner,
    COALESCE(SUM(total_amount), 0) AS total_recorded_revenue,
    ROUND(AVG(total_amount), 2) AS avg_non_null_order_amount,
    ROUND(AVG(COALESCE(total_amount, 0)), 2) AS avg_across_all_20_orders
FROM a02_orders;

-- 2. Regional and category aggregation on a01_store_sales (8 rows)
SELECT
    product_category,
    COUNT(*) AS order_count,
    SUM(quantity) AS total_units,
    SUM(order_amount) AS gross_sales,
    SUM(COALESCE(discount, 0)) AS total_discount,
    SUM(order_amount - COALESCE(discount, 0)) AS net_sales,
    ROUND(AVG(order_amount), 2) AS avg_order_value
FROM a01_store_sales
GROUP BY product_category
ORDER BY net_sales DESC;

-- 3. WHERE vs HAVING demonstrated on a01_es (10,291 public salary records across 42 departments)
-- Filter individual rows with Base_Salary > 0 in WHERE, then filter departments with >= 200 employees and avg salary > $85,000 in HAVING
SELECT
    Department,
    Department_Name,
    COUNT(*) AS headcount,
    ROUND(MIN(Base_Salary), 2) AS min_base_salary,
    ROUND(AVG(Base_Salary), 2) AS avg_base_salary,
    ROUND(MAX(Base_Salary), 2) AS max_base_salary
FROM a01_es
WHERE Base_Salary > 0
GROUP BY Department, Department_Name
HAVING COUNT(*) >= 200
   AND AVG(Base_Salary) > 85000
ORDER BY avg_base_salary DESC;
