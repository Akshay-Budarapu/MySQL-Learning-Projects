-- =============================================================================
-- Practical SQL Interview Problems (Problems 01 to 15) - Complete SQL Script
-- Target: MySQL 8.0+
-- Provenance: Newly authored interview solutions verified against archive tables
-- =============================================================================

-- Problem 01: Find the Second-Highest Distinct Salary (a06_employees)
WITH cte_salary_ranks AS (
    SELECT emp_id, emp_name, dept_id, salary,
           DENSE_RANK() OVER (ORDER BY salary DESC) AS salary_rank
    FROM a06_employees
)
SELECT emp_id, emp_name, dept_id, salary
FROM cte_salary_ranks
WHERE salary_rank = 2;

-- Problem 02: Find the Highest Salary in Each Department (a06_employees + a06_departments)
WITH cte_dept_top AS (
    SELECT e.emp_id, e.emp_name, e.dept_id,
           COALESCE(d.dept_name, 'Unmapped Dept (40)') AS dept_name,
           e.salary,
           DENSE_RANK() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS rnk
    FROM a06_employees e
    LEFT JOIN a06_departments d ON e.dept_id = d.dept_id
)
SELECT dept_id, dept_name, emp_id, emp_name, salary AS highest_dept_salary
FROM cte_dept_top
WHERE rnk = 1
ORDER BY dept_id, emp_id;

-- Problem 03: Find Employees Earning Above Their Department Average (a06_employees)
WITH cte_emp_vs_avg AS (
    SELECT emp_id, emp_name, dept_id, salary,
           ROUND(AVG(salary) OVER (PARTITION BY dept_id), 2) AS dept_avg_salary
    FROM a06_employees
)
SELECT emp_id, emp_name, dept_id, salary, dept_avg_salary,
       ROUND(salary - dept_avg_salary, 2) AS amount_above_avg
FROM cte_emp_vs_avg
WHERE salary > dept_avg_salary
ORDER BY dept_id, salary DESC;

-- Problem 04: Identify Duplicate Records (zero_employee_records)
SELECT emp_name, department, city, salary, joining_date,
       COUNT(*) AS duplicate_count,
       MIN(emp_id) AS canonical_id_to_keep,
       GROUP_CONCAT(emp_id ORDER BY emp_id) AS all_emp_ids
FROM zero_employee_records
GROUP BY emp_name, department, city, salary, joining_date
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC, canonical_id_to_keep ASC;

-- Problem 05: Find Customers Who Have Never Placed an Order (a03_customers + a03_orders)
SELECT c.customer_id, c.customer_name, c.city, c.phone
FROM a03_customers c
LEFT JOIN a03_orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- Problem 06: Calculate Monthly Revenue (myntra_order_master)
SELECT DATE_FORMAT(created_on, '%Y-%m') AS year_month_code,
       order_month,
       COUNT(*) AS total_order_lines,
       ROUND(SUM(final_amount), 2) AS total_final_revenue,
       ROUND(SUM(CASE WHEN order_status = 'C' THEN final_amount ELSE 0 END), 2) AS realized_completed_revenue
FROM myntra_order_master
GROUP BY DATE_FORMAT(created_on, '%Y-%m'), order_month
ORDER BY year_month_code;

-- Problem 07: Rank Employees Using Window Functions (a06_employees)
SELECT dept_id, emp_id, emp_name, salary,
       ROW_NUMBER() OVER (PARTITION BY dept_id ORDER BY salary DESC, emp_id ASC) AS row_num,
       RANK()       OVER (PARTITION BY dept_id ORDER BY salary DESC) AS rnk,
       DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS dense_rnk
FROM a06_employees
ORDER BY dept_id, salary DESC, emp_id ASC;

-- Problem 08: Find the Top Three Products / Categories by Sales (myntra_order_master)
SELECT article_type,
       COUNT(*) AS order_lines,
       ROUND(SUM(final_amount), 2) AS total_revenue
FROM myntra_order_master
GROUP BY article_type
ORDER BY total_revenue DESC
LIMIT 3;

-- Problem 09: Calculate Running Totals (zero_sales_data)
SELECT Sale_ID, Sale_Date, Region, Sales_Rep, Sales_Amount,
       SUM(Sales_Amount) OVER (
           ORDER BY Sale_Date ASC, Sale_ID ASC
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS company_running_total
FROM zero_sales_data
ORDER BY Sale_Date ASC, Sale_ID ASC;

-- Problem 10: Identify Customers with Repeated Orders (a06_customer + a06_orderss)
SELECT c.customer_id, c.customer_name, c.city,
       COUNT(o.order_id) AS total_orders_placed,
       SUM(o.amount) AS total_order_amount
FROM a06_customer c
INNER JOIN a06_orderss o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.city
HAVING COUNT(o.order_id) > 1
ORDER BY total_orders_placed DESC;

-- Problem 11: Find Orders with No Delivery Record or Status Conflict (a02_orders & a06_orders/deliveries)
SELECT o.order_id, o.customer_id, o.restaurant_id, o.order_date, o.total_amount
FROM a02_orders o
LEFT JOIN a02_delivery_partners dp ON o.delivery_partner_id = dp.partner_id
WHERE dp.partner_id IS NULL;

-- Problem 12: Compare Monthly Sales with LAG() (myntra_order_master)
WITH cte_monthly_sales AS (
    SELECT MONTH(created_on) AS month_num, order_month,
           COUNT(*) AS order_lines,
           ROUND(SUM(final_amount), 2) AS monthly_revenue
    FROM myntra_order_master
    GROUP BY MONTH(created_on), order_month
)
SELECT month_num, order_month, order_lines, monthly_revenue,
       LAG(monthly_revenue, 1) OVER (ORDER BY month_num) AS prev_month_revenue,
       ROUND(
           (monthly_revenue - LAG(monthly_revenue, 1) OVER (ORDER BY month_num)) * 100.0
           / NULLIF(LAG(monthly_revenue, 1) OVER (ORDER BY month_num), 0), 2
       ) AS mom_growth_pct
FROM cte_monthly_sales
ORDER BY month_num;

-- Problem 13: Find the Percentage of Returned Orders (a06_rrm vs myntra_orm)
SELECT
    (SELECT COUNT(*) FROM myntra_orm) AS march_dispatched_orders,
    COUNT(*) AS march_return_report_rows,
    SUM(CASE WHEN status = 'Return' THEN 1 ELSE 0 END) AS march_customer_returns,
    SUM(CASE WHEN status = 'RTO'    THEN 1 ELSE 0 END) AS march_rto_orders,
    ROUND(SUM(CASE WHEN status = 'Return' THEN 1 ELSE 0 END) * 100.0 / (SELECT COUNT(*) FROM myntra_orm), 2) AS customer_return_rate_pct
FROM a06_rrm;

-- Problem 14: Identify Unsettled / Failed Payments (a04_transactions)
SELECT t.transaction_id, t.transaction_date, c.customer_name, a.account_id,
       COALESCE(m.merchant_name, '[Unregistered Merchant 204]') AS merchant_name,
       t.amount, t.payment_status
FROM a04_transactions t
INNER JOIN a04_accounts a ON t.account_id = a.account_id
INNER JOIN a04_customer c ON a.customer_id = c.customer_id
LEFT JOIN a04_merchants m ON t.merchant_id = m.merchant_id
WHERE t.payment_status <> 'Success'
ORDER BY t.amount DESC;

-- Problem 15: Calculate Average Delivery Time (myntra_order_master)
SELECT order_month,
       COUNT(*) AS delivered_order_lines,
       ROUND(AVG(DATEDIFF(packed_on, created_on)), 2) AS avg_packing_days,
       ROUND(AVG(DATEDIFF(delivered_on, created_on)), 2) AS avg_total_order_to_delivery_days
FROM myntra_order_master
WHERE delivered_on IS NOT NULL AND created_on IS NOT NULL
GROUP BY order_month
ORDER BY FIELD(order_month, 'January', 'February', 'March');
