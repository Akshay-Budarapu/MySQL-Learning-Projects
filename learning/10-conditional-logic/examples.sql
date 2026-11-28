-- Module 10: Conditional Logic (CASE, IF, IFNULL, COALESCE, NULLIF)
-- Target: MySQL 8.0+
-- Note: Newly developed supplementary queries verified against a03_employees, a01_store_sales, and a04_transactions

-- 1. Searched CASE expression validating salary_category in a03_employees (10 rows)
SELECT
    id,
    full_name,
    department,
    salary,
    salary_category AS stored_category,
    CASE
        WHEN salary >= 80000 THEN 'High Salary'
        WHEN salary >= 40000 THEN 'Medium Salary'
        ELSE 'Low Salary'
    END AS computed_category,
    COALESCE(email, 'missing_email@company.local') AS safe_email
FROM a03_employees
ORDER BY salary DESC;

-- 2. Conditional Aggregation (Pivoting rows into columns with SUM(CASE WHEN ...)) on a04_transactions (10 rows)
-- Verified output: Success = 6 txns (Rs. 26,000.00), Failed = 4 txns (Rs. 18,500.00)
SELECT
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN payment_status = 'Success' THEN 1 ELSE 0 END) AS success_count,
    SUM(CASE WHEN payment_status = 'Failed'  THEN 1 ELSE 0 END) AS failed_count,
    SUM(CASE WHEN payment_status = 'Success' THEN amount ELSE 0 END) AS successful_volume,
    SUM(CASE WHEN payment_status = 'Failed'  THEN amount ELSE 0 END) AS failed_volume,
    ROUND(
        SUM(CASE WHEN payment_status = 'Success' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS success_rate_pct
FROM a04_transactions;

-- 3. Handling NULL discounts in a01_store_sales using IFNULL / COALESCE and NULLIF
SELECT
    order_id,
    customer_name,
    product_category,
    order_amount,
    discount AS raw_discount,
    COALESCE(discount, 0) AS effective_discount,
    (order_amount - COALESCE(discount, 0)) AS net_payable,
    ROUND(COALESCE(discount, 0) * 100.0 / NULLIF(order_amount, 0), 2) AS discount_pct
FROM a01_store_sales
ORDER BY order_id;
