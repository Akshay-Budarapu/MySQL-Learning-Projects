-- Module 11: SQL Joins - Comprehensive Examples Across Archive Databases
-- Target: MySQL 8.0+
-- Note: Newly developed supplementary queries verified against a02, a03, a04, a05, and a06 schemas

-- 1. Multi-table INNER JOIN: Full order invoice breakdown in a04 (customers -> orders -> order_items -> products)
SELECT
    o.order_id,
    o.order_date,
    c.name AS customer_name,
    c.city,
    p.product_name,
    p.category,
    oi.quantity,
    p.price AS unit_price,
    (oi.quantity * p.price) AS line_item_total
FROM a04_orders o
INNER JOIN a04_customers c ON o.customer_id = c.customer_id
INNER JOIN a04_order_items oi ON o.order_id = oi.order_id
INNER JOIN a04_products p ON oi.product_id = p.product_id
ORDER BY o.order_id, oi.order_item_id;

-- 2. LEFT JOIN anti-join pattern: Find customers in a03_customers who have NEVER placed an order in a03_orders
-- Verified output: (5, 'Karan', 'Jaipur'), (7, 'Rohit', 'Mumbai'), (8, 'Anjali', 'Surat')
SELECT
    c.customer_id,
    c.customer_name,
    c.city
FROM a03_customers c
LEFT JOIN a03_orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- 3. LEFT JOIN orphan detection: Find transactions in a04_transactions referencing a missing merchant_id in a04_merchants
-- Verified output: transaction_id 304 and 310 reference merchant_id = 204 (not in a04_merchants)
SELECT
    t.transaction_id,
    t.account_id,
    t.merchant_id AS orphan_merchant_id,
    m.merchant_name,
    t.amount,
    t.payment_status
FROM a04_transactions t
LEFT JOIN a04_merchants m ON t.merchant_id = m.merchant_id
WHERE m.merchant_id IS NULL;

-- 4. SELF JOIN (1): Employee to Manager hierarchy in a03_emp
SELECT
    e.EmpID AS employee_id,
    e.EmpName AS employee_name,
    e.Department,
    e.Salary AS employee_salary,
    COALESCE(m.EmpName, '[Top-Level Manager]') AS manager_name,
    m.Salary AS manager_salary
FROM a03_emp e
LEFT JOIN a03_emp m ON e.ManagerID = m.EmpID
ORDER BY e.EmpID;

-- 5. SELF JOIN (2): Customer referral network in a02_customers (referral_id -> customer_id)
SELECT
    c.customer_id,
    c.name AS customer_name,
    c.city,
    c.signup_date,
    r.customer_id AS referred_by_id,
    COALESCE(r.name, 'Direct Organic Signup') AS referred_by_customer
FROM a02_customers c
LEFT JOIN a02_customers r ON c.referral_id = r.customer_id
ORDER BY c.customer_id;
