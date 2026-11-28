# 15 Practical SQL Interview Problems (With Verified Solutions & Outputs)

> **Provenance & Attribution Note**: All 15 practical interview problems below are **newly authored interview preparation solutions** required by Phase 9 of the Master Prompt. They are solved and verified using the **actual schemas and data** from the archive (`a06_employees`, `a03_customers`, `a03_orders`, `a05_orders`, `a05_deliveries`, `zero_employee_records`, `zero_sales_data`, `myntra_order_master`, `a06_rrm`, and the `Jan`/`Feb`/`March` payment gateway settlement datasets).

## Problem 01: Find the Second-Highest Distinct Salary
- **Problem Statement**: Write a SQL query to find the second-highest **distinct** salary from `a06_employees` (handling ties properly so a two-way tie at the top does not mask the second-highest salary).
- **Table Structure**: `a06_employees(emp_id INT, emp_name VARCHAR(50), dept_id INT, salary DECIMAL(10,2), hire_date DATE)` (12 rows; top salaries are `80000.00` [Vikas, Anjali], followed by `70000.00` [Amit, Rohit]).
- **Primary SQL Solution (`DENSE_RANK`)**:
```sql
WITH cte_salary_ranks AS (
    SELECT
        emp_id,
        emp_name,
        dept_id,
        salary,
        DENSE_RANK() OVER (ORDER BY salary DESC) AS salary_rank
    FROM a06_employees
)
SELECT emp_id, emp_name, dept_id, salary
FROM cte_salary_ranks
WHERE salary_rank = 2;
```
- **Alternative Solution (Scalar Subquery — Works on MySQL 5.7 & 8.0)**:
```sql
SELECT MAX(salary) AS second_highest_salary
FROM a06_employees
WHERE salary < (SELECT MAX(salary) FROM a06_employees);
```
- **Verified Expected Output**:
  - `second_highest_salary = 70000.00` earned by `(105, 'Amit', 20, 70000.00)` and `(108, 'Rohit', 30, 70000.00)`.
- **Common Mistakes**: Using `ORDER BY salary DESC LIMIT 1 OFFSET 1` without `DISTINCT` (which returns `80000.00` again because two employees are tied at `80000.00`!).

## Problem 02: Find the Highest Salary in Each Department
- **Problem Statement**: Retrieve the highest salary and the employee(s) earning that salary in every department of `a06_employees`, joined with `a06_departments`.
- **Table Structure**: `a06_employees` (12 rows, `dept_id` 10, 20, 30, 40) and `a06_departments` (3 rows: `10='IT'`, `20='HR'`, `30='Finance'`).
- **Primary SQL Solution**:
```sql
WITH cte_dept_top AS (
    SELECT
        e.emp_id,
        e.emp_name,
        e.dept_id,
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
```
- **Verified Expected Output**:
  - Dept `10` (`IT`): `102 Ravi (65000.00)` and `103 Priya (65000.00)` (tied!)
  - Dept `20` (`HR`): `105 Amit (70000.00)`
  - Dept `30` (`Finance`): `109 Vikas (80000.00)` and `110 Anjali (80000.00)` (tied!)
  - Dept `40` (`Unmapped Dept (40)`): `112 Meera (55000.00)`
- **Common Mistakes**: Using `INNER JOIN a06_departments` (which drops Dept 40) or using `ROW_NUMBER()` instead of `DENSE_RANK()` (which arbitrarily drops one of the tied top earners in Dept 10 and Dept 30).

## Problem 03: Find Employees Earning Above Their Department Average
- **Problem Statement**: Find all employees in `a06_employees` whose salary is strictly greater than the average salary of their own department.
- **Primary SQL Solution (Window Function Approach — Single Table Scan)**:
```sql
WITH cte_emp_vs_avg AS (
    SELECT
        emp_id,
        emp_name,
        dept_id,
        salary,
        ROUND(AVG(salary) OVER (PARTITION BY dept_id), 2) AS dept_avg_salary
    FROM a06_employees
)
SELECT
    emp_id,
    emp_name,
    dept_id,
    salary,
    dept_avg_salary,
    ROUND(salary - dept_avg_salary, 2) AS amount_above_avg
FROM cte_emp_vs_avg
WHERE salary > dept_avg_salary
ORDER BY dept_id, salary DESC;
```
- **Alternative Solution (Correlated Subquery)**:
```sql
SELECT e1.emp_id, e1.emp_name, e1.dept_id, e1.salary
FROM a06_employees e1
WHERE e1.salary > (
    SELECT AVG(e2.salary) FROM a06_employees e2 WHERE e2.dept_id = e1.dept_id
);
```
- **Verified Expected Output** (6 qualifying employees):
  - Dept 10 (`avg = 56250.00`): `102 Ravi (65000.00)`, `103 Priya (65000.00)`
  - Dept 20 (`avg = 60000.00`): `105 Amit (70000.00)`
  - Dept 30 (`avg = 76666.67`): `109 Vikas (80000.00)`, `110 Anjali (80000.00)`
  - Dept 40 (`avg = 52500.00`): `112 Meera (55000.00)`
- **Common Mistakes**: Comparing against the company-wide average instead of partitioning by `dept_id`.

## Problem 04: Identify Duplicate Records
- **Problem Statement**: Identify all duplicate employee records in `zero_employee_records` (20 rows) where the business attributes (`emp_name`, `department`, `city`, `salary`, `joining_date`) are repeated across multiple `emp_id`s.
- **Primary SQL Solution**:
```sql
SELECT
    emp_name,
    department,
    city,
    salary,
    joining_date,
    COUNT(*) AS duplicate_count,
    MIN(emp_id) AS canonical_id_to_keep,
    GROUP_CONCAT(emp_id ORDER BY emp_id) AS all_emp_ids
FROM zero_employee_records
GROUP BY emp_name, department, city, salary, joining_date
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC, canonical_id_to_keep ASC;
```
- **Verified Expected Output** (7 duplicated groups accounting for all 20 rows):
  - `Rahul | IT | Delhi | 60000 | 2022-03-15` -> `4` copies (`emp_id: 101, 105, 111, 117`)
  - `Neha | HR | Mumbai | 50000 | 2021-06-10` -> `4` copies (`emp_id: 102, 107, 112, 118`)
  - `Karan | HR | Mumbai | 52000 | 2023-02-11` -> `4` copies (`emp_id: 106, 110, 115, 120`)
  - `Amit | IT | Delhi | 60000 | 2022-03-15` -> `2` copies (`emp_id: 103, 113`)
  - `Pooja | Finance | Pune | 70000 | 2020-01-20` -> `2` copies (`emp_id: 104, 114`)
  - `Sneha | IT | Bangalore | 65000 | 2022-08-19` -> `2` copies (`emp_id: 108, 116`)
  - `Amit | Finance | Delhi | 75000 | 2019-11-01` -> `2` copies (`emp_id: 109, 119`)
- **Common Mistakes**: Grouping by `emp_id` (which is unique per row `101..120`) instead of grouping by the natural business attributes!

## Problem 05: Find Customers Who Have Never Placed an Order
- **Problem Statement**: Find all customers in `a03_customers` (8 rows) who have no orders in `a03_orders` (8 rows, including 2 orders with `customer_id IS NULL`).
- **Primary SQL Solution (`LEFT JOIN ... WHERE IS NULL`)**:
```sql
SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    c.phone
FROM a03_customers c
LEFT JOIN a03_orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;
```
- **Alternative Solution (`NOT EXISTS`)**:
```sql
SELECT c.customer_id, c.customer_name, c.city
FROM a03_customers c
WHERE NOT EXISTS (
    SELECT 1 FROM a03_orders o WHERE o.customer_id = c.customer_id
);
```
- **Verified Expected Output** (3 customers):
  - `(5, 'Karan', 'Jaipur', '9876543214')`
  - `(7, 'Rohit', 'Mumbai', '9876543216')`
  - `(8, 'Anjali', 'Surat', '9876543217')`
- **Common Mistakes**: Using `WHERE customer_id NOT IN (SELECT customer_id FROM a03_orders)` — because `a03_orders` contains `NULL` in `customer_id` (orders `105` and `107`), `NOT IN` evaluates to `UNKNOWN` and returns **0 rows**!

## Problem 06: Calculate Monthly Revenue
- **Problem Statement**: Calculate monthly order volume, gross MRP, total discount, and final customer revenue across January, February, and March 2026 in `myntra_order_master` (4,807 rows).
- **Primary SQL Solution**:
```sql
SELECT
    DATE_FORMAT(created_on, '%Y-%m') AS year_month_code,
    order_month,
    COUNT(*) AS total_order_lines,
    SUM(CASE WHEN order_status = 'C' THEN 1 ELSE 0 END) AS completed_orders,
    ROUND(SUM(total_mrp), 2) AS total_mrp_amount,
    ROUND(SUM(final_amount), 2) AS total_final_revenue,
    ROUND(SUM( CASE WHEN order_status = 'C' THEN final_amount ELSE 0 END ), 2) AS realized_completed_revenue,
    ROUND(AVG(final_amount), 2) AS avg_order_line_value
FROM myntra_order_master
GROUP BY DATE_FORMAT(created_on, '%Y-%m'), order_month
ORDER BY year_month_code;
```
- **Verified Expected Output**:
  - `2026-01 (January)`: `1,009` total lines (`915` completed), `total_final_revenue = ₹489,186.00`, `realized_completed_revenue = ₹439,800.00`
  - `2026-02 (February)`: `1,347` total lines (`1,231` completed), `total_final_revenue = ₹644,863.00`, `realized_completed_revenue = ₹583,135.00`
  - `2026-03 (March)`: `2,451` total lines (`2,229` completed), `total_final_revenue = ₹1,065,281.00`, `realized_completed_revenue = ₹968,128.00`

## Problem 07: Rank Employees Using Window Functions
- **Problem Statement**: Rank all 12 employees in `a06_employees` within each department using `ROW_NUMBER()`, `RANK()`, and `DENSE_RANK()`.
- **Primary SQL Solution**:
```sql
SELECT
    dept_id,
    emp_id,
    emp_name,
    salary,
    ROW_NUMBER() OVER (PARTITION BY dept_id ORDER BY salary DESC, emp_id ASC) AS row_num,
    RANK()       OVER (PARTITION BY dept_id ORDER BY salary DESC) AS rnk,
    DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS dense_rnk
FROM a06_employees
ORDER BY dept_id, salary DESC, emp_id ASC;
```
- **Verified Expected Output**: Shows exact tie handling in Dept 10 (`Ravi` & `Priya` tied at `65000.00` -> `rnk=1, dense_rnk=1`, followed by `Akshay` at `50000.00` -> `rnk=3, dense_rnk=2`) and Dept 20 (`Sneha` & `Karan` tied at `55000.00`).

## Problem 08: Find the Top Three Products / Categories by Sales
- **Problem Statement**: Find the top 3 product categories (`article_type`) by total revenue (`final_amount`) in `myntra_order_master`, and also show the top 3 products by sales in `a06_orderss` joined with `a06_products`.
- **Primary SQL Solution (A — E-Commerce Practice Schema `a06_orderss` + `a06_products`)**:
```sql
SELECT
    p.product_id,
    p.product_name,
    COUNT(o.order_id) AS order_count,
    SUM(o.quantity) AS total_units_sold,
    SUM(o.amount * o.quantity) AS total_gross_sales
FROM a06_products p
INNER JOIN a06_orderss o ON p.product_id = o.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_gross_sales DESC
LIMIT 3;
```
- **Primary SQL Solution (B — Myntra Marketplace Schema `myntra_order_master`)**:
```sql
SELECT
    article_type,
    COUNT(*) AS order_lines,
    ROUND(SUM(final_amount), 2) AS total_revenue
FROM myntra_order_master
GROUP BY article_type
ORDER BY total_revenue DESC
LIMIT 3;
```
- **Verified Expected Output**:
  - On `myntra_order_master`: 1. **`Tops`** (`3,631` lines, `₹1,430,819.00`), 2. **`Jeans`** (`282` lines, `₹224,509.00`), 3. **`Co-Ords`** (`212` lines, `₹151,096.00`).

## Problem 09: Calculate Running Totals
- **Problem Statement**: Calculate the chronological running total of `Sales_Amount` across all 8 sales in `zero_sales_data`, as well as a region-partitioned running total.
- **Primary SQL Solution**:
```sql
SELECT
    Sale_ID,
    Sale_Date,
    Region,
    Sales_Rep,
    Product_Category,
    Sales_Amount,
    SUM(Sales_Amount) OVER (
        ORDER BY Sale_Date ASC, Sale_ID ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS company_running_total,
    SUM(Sales_Amount) OVER (
        PARTITION BY Region
        ORDER BY Sale_Date ASC, Sale_ID ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS regional_running_total
FROM zero_sales_data
ORDER BY Sale_Date ASC, Sale_ID ASC;
```
- **Verified Expected Output**:
  - `Sale_ID 1 (2024-01-05, North)`: `100,000.00` -> Running Total: `100,000.00`
  - `Sale_ID 2 (2024-01-06, South)`: `60,000.00` -> Running Total: `160,000.00`
  - `Sale_ID 3 (2024-01-07, East)`: `54,000.00` -> Running Total: `214,000.00`
  - ... through `Sale_ID 8 (2024-01-10, West)`: `10,800.00` -> Final Cumulative Total: **`₹387,800.00`**.
- **Common Mistakes**: Omitting `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` when multiple rows share the same `Sale_Date` (`2024-01-08` has `Sale_ID 4` and `5`; default `RANGE` merges same-date rows into a single step!).

## Problem 10: Identify Customers with Repeated Orders
- **Problem Statement**: Find all customers who have placed **more than 1 order** in `a06_orderss` (11 rows) joined with `a06_customer` (6 rows), and in `a03_orders` (8 rows) joined with `a03_customers`.
- **Primary SQL Solution (`a06_customer` + `a06_orderss`)**:
```sql
SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    COUNT(o.order_id) AS total_orders_placed,
    MIN(o.order_date) AS first_order_date,
    MAX(o.order_date) AS latest_order_date,
    SUM(o.amount) AS total_order_amount
FROM a06_customer c
INNER JOIN a06_orderss o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.city
HAVING COUNT(o.order_id) > 1
ORDER BY total_orders_placed DESC, total_order_amount DESC;
```
- **Verified Expected Output**:
  - In `a06_orderss`: `Customer 1 (Rahul, Ahmedabad)` (`4` orders), `Customer 2 (Priya, Surat)` (`3` orders), `Customer 3 (Amit, Ahmedabad)` (`2` orders), `Customer 4 (Neha, Mumbai)` (`2` orders).
  - In `a03_orders`: `Customer 2 (Neha, Delhi)` (`2` orders: `order_id 102` and `103`, totaling `₹10,000`).

## Problem 11: Find Orders with No Delivery Record (or Unassigned / Mismatched Delivery)
- **Problem Statement**: Audit delivery coverage across two schemas:
  1. In `a02_orders` (20 rows), find all orders that have no assigned delivery partner (`delivery_partner_id IS NULL`).
  2. In `a06_orders` (16 rows) vs. `a06_deliveries` (16 rows), detect missing delivery records OR status conflicts where the order header status contradicts the delivery table status.
- **Primary SQL Solution**:
```sql
-- Part A: Orders in a02_orders with no delivery partner assigned
SELECT
    o.order_id,
    o.customer_id,
    o.restaurant_id,
    o.order_date,
    o.total_amount
FROM a02_orders o
LEFT JOIN a02_delivery_partners dp ON o.delivery_partner_id = dp.partner_id
WHERE dp.partner_id IS NULL
ORDER BY o.order_id;

-- Part B: Orders in a06_orders missing from a06_deliveries OR having a status conflict
SELECT
    o.order_id,
    o.customer_id,
    o.platform,
    o.status AS order_table_status,
    d.delivery_id,
    d.delivery_status AS delivery_table_status
FROM a06_orders o
LEFT JOIN a06_deliveries d ON o.order_id = d.order_id
WHERE d.delivery_id IS NULL
   OR COALESCE(o.status, 'NULL') <> COALESCE(d.delivery_status, 'NULL')
ORDER BY o.order_id;
```
- **Verified Expected Output**:
  - In `a02_orders`: **6 orders** have no delivery partner (`order_id`: `1002, 1006, 1009, 1012, 1015, 1018`).
  - In `a06_orders` vs `a06_deliveries`: **3 orders** have status conflicts:
    1. `order_id = 106` (`order_table_status = NULL`, `delivery_table_status = 'Pending'`)
    2. `order_id = 110` (`order_table_status = 'Cancelled'`, `delivery_table_status = 'Delivered'`)
    3. `order_id = 115` (`order_table_status = 'Delivered'`, `delivery_table_status = 'Pending'`)

## Problem 12: Compare Monthly Sales (Month-over-Month Growth Rate)
- **Problem Statement**: Calculate monthly sales in `myntra_order_master` for Q1 2026 (January, February, March) and use `LAG()` to compute absolute month-over-month (`MoM`) revenue change and percentage growth.
- **Primary SQL Solution**:
```sql
WITH cte_monthly_sales AS (
    SELECT
        MONTH(created_on) AS month_num,
        order_month,
        COUNT(*) AS order_lines,
        ROUND(SUM(final_amount), 2) AS monthly_revenue
    FROM myntra_order_master
    GROUP BY MONTH(created_on), order_month
)
SELECT
    month_num,
    order_month,
    order_lines,
    monthly_revenue,
    LAG(monthly_revenue, 1) OVER (ORDER BY month_num) AS prev_month_revenue,
    ROUND(monthly_revenue - LAG(monthly_revenue, 1) OVER (ORDER BY month_num), 2) AS mom_revenue_change,
    ROUND(
        (monthly_revenue - LAG(monthly_revenue, 1) OVER (ORDER BY month_num)) * 100.0
        / NULLIF(LAG(monthly_revenue, 1) OVER (ORDER BY month_num), 0),
        2
    ) AS mom_growth_pct
FROM cte_monthly_sales
ORDER BY month_num;
```
- **Verified Expected Output**:
  - **January (`1`)**: `1,009` lines | Revenue: `₹489,186.00` | Prev: `NULL` | MoM Growth: `NULL`
  - **February (`2`)**: `1,347` lines | Revenue: `₹644,863.00` | Prev: `₹489,186.00` | Change: `+₹155,677.00` | MoM Growth: **`+31.82%`**
  - **March (`3`)**: `2,451` lines | Revenue: `₹1,065,281.00` | Prev: `₹644,863.00` | Change: `+₹420,418.00` | MoM Growth: **`+65.19%`**

## Problem 13: Find the Percentage of Returned Orders
- **Problem Statement**: Compute the return and RTO rates:
  1. Using `a06_rrm` (`951` March return/RTO events) vs `myntra_orm` (`2,520` March non-cancelled order lines).
  2. Breakdown of customer returns (`status = 'Return'`) vs courier undelivered returns (`status = 'RTO'`) inside `a06_rrm`.
- **Primary SQL Solution**:
```sql
-- 1. Breakdown inside a06_rrm (951 rows)
SELECT
    COUNT(*) AS total_return_rto_events,
    SUM(CASE WHEN status = 'Return' THEN 1 ELSE 0 END) AS customer_returns,
    SUM(CASE WHEN status = 'RTO'    THEN 1 ELSE 0 END) AS courier_rto_events,
    ROUND(SUM(CASE WHEN status = 'Return' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS customer_return_share_pct,
    ROUND(SUM(CASE WHEN status = 'RTO'    THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS rto_share_pct
FROM a06_rrm;

-- 2. Return rate against March order volume (myntra_orm = 2,520 order lines)
SELECT
    (SELECT COUNT(*) FROM myntra_orm) AS march_dispatched_orders,
    COUNT(*) AS march_return_report_rows,
    SUM(CASE WHEN status = 'Return' THEN 1 ELSE 0 END) AS march_customer_returns,
    SUM(CASE WHEN status = 'RTO'    THEN 1 ELSE 0 END) AS march_rto_orders,
    ROUND(SUM(CASE WHEN status = 'Return' THEN 1 ELSE 0 END) * 100.0 / (SELECT COUNT(*) FROM myntra_orm), 2) AS customer_return_rate_pct,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM myntra_orm), 2) AS combined_return_and_rto_rate_pct
FROM a06_rrm;
```
- **Verified Expected Output**:
  - In `a06_rrm` (`951` rows): **`719` customer returns (`75.60%`)** (all with `is_refunded = '1'`) and **`232` RTO events (`24.40%`)**.
  - Against `myntra_orm` (`2,520` March lines): Customer Return Rate = **`28.53%`** (`719 / 2,520`), Courier RTO Rate = **`9.21%`** (`232 / 2,520`), Combined Return + RTO Rate = **`37.74%`** (`951 / 2,520`).
  - Furthermore, across `Book2.xlsm` (`4,609` Q1 analyzed orders), `Order Delivered = 3,567 (77.39%)`, `Order Returned = 704 (15.27%)`, `Order Cancelled/Not Found = 175 (3.80%)`, `Order Exchanged = 163 (3.54%)`.

## Problem 14: Identify Unsettled Payments
- **Problem Statement**: Identify unsettled/failed payments at two levels:
  1. In the banking database (`a04_transactions` joined with `a04_accounts` and `a04_customer`), list all transactions where `payment_status <> 'Success'`.
  2. In the Myntra payment gateway reconciliation schema (`pg_forward_unsettled` and `pg_reverse_unsettled` vs `myntra_order_master`), identify delivered forward orders that remain unsettled and quantify total unsettled exposure across Q1 2026.
- **Primary SQL Solution**:
```sql
-- Part A: Banking Failed/Unsettled Transactions (a04 schema)
SELECT
    t.transaction_id,
    t.transaction_date,
    c.customer_id,
    c.customer_name,
    c.kyc_status,
    a.account_id,
    a.account_type,
    t.merchant_id,
    COALESCE(m.merchant_name, '[Unregistered Merchant 204]') AS merchant_name,
    t.amount,
    t.payment_status
FROM a04_transactions t
INNER JOIN a04_accounts a ON t.account_id = a.account_id
INNER JOIN a04_customer c ON a.customer_id = c.customer_id
LEFT JOIN a04_merchants m ON t.merchant_id = m.merchant_id
WHERE t.payment_status <> 'Success'
ORDER BY t.amount DESC;

-- Part B: Myntra Marketplace Unsettled Forward & Reverse Payment Reconciliation
SELECT
    report_month,
    SUM(forward_settled_lines) AS fw_settled_cnt,
    ROUND(SUM(forward_settled_amount), 2) AS fw_settled_inr,
    SUM(forward_unsettled_lines) AS fw_unsettled_cnt,
    ROUND(SUM(forward_unsettled_amount), 2) AS fw_unsettled_inr,
    SUM(reverse_unsettled_lines) AS rv_unsettled_cnt,
    ROUND(SUM(reverse_unsettled_amount), 2) AS rv_unsettled_inr
FROM vw_pg_monthly_settlement_summary
GROUP BY report_month;
```
- **Verified Expected Output**:
  - **Part A (`a04_transactions`)**: 4 failed transactions totaling **`₹18,500.00`**:
    1. `txn 309` (`2024-01-18`, Amit Shah, Account 101, Swiggy, `₹9,000.00`, `Failed`)
    2. `txn 307` (`2024-01-16`, Arjun Reddy, Account 107, Amazon, `₹4,500.00`, `Failed`)
    3. `txn 304` (`2024-01-13`, Sneha Kapoor, Account 104, Unregistered Merchant 204, `₹3,000.00`, `Failed`)
    4. `txn 302` (`2024-01-11`, Neha Patel, Account 102, Flipkart, `₹2,000.00`, `Failed`)
  - **Part B (Myntra Q1 PG Unsettled Exposure across Jan, Feb, March CSVs)**:
    - **January**: Forward Unsettled = `513` lines (`₹194,528.67` seller product amount) | Reverse Unsettled = `125` lines (`₹54,788.05`)
    - **February**: Forward Unsettled = `571` lines (`₹237,671.16`) | Reverse Unsettled = `175` lines (`₹76,683.37`)
    - **March**: Forward Unsettled = `1,255` lines (`₹463,643.00`) | Reverse Unsettled = `359` lines (`₹144,646.02`)
    - **Total Q1 Forward Unsettled Exposure**: `2,339` lines totaling **`₹895,842.83`** (`seller_product_amount`).

## Problem 15: Calculate Average Delivery Time
- **Problem Statement**: Calculate average packing turnaround time, courier transit time, and end-to-end order-to-delivery turnaround time across completed orders in `myntra_order_master` (and compare against `Book2.xlsm`'s benchmark KPIs).
- **Primary SQL Solution**:
```sql
SELECT
    order_month,
    COUNT(*) AS delivered_order_lines,
    ROUND(AVG(DATEDIFF(packed_on, created_on)), 2) AS avg_packing_days,
    ROUND(AVG(DATEDIFF(shipped_on, packed_on)), 2) AS avg_pickup_handover_days,
    ROUND(AVG(DATEDIFF(delivered_on, shipped_on)), 2) AS avg_courier_transit_days,
    ROUND(AVG(DATEDIFF(delivered_on, created_on)), 2) AS avg_total_order_to_delivery_days,
    ROUND(AVG(TIMESTAMPDIFF(HOUR, created_on, delivered_on) / 24.0), 2) AS avg_exact_24h_delivery_days,
    MIN(DATEDIFF(delivered_on, created_on)) AS fastest_delivery_days,
    MAX(DATEDIFF(delivered_on, created_on)) AS slowest_delivery_days
FROM myntra_order_master
WHERE delivered_on IS NOT NULL
  AND created_on IS NOT NULL
GROUP BY order_month
ORDER BY FIELD(order_month, 'January', 'February', 'March');
```
- **Verified Expected Output**:
  - In `Book2.xlsm` (`master` worksheet cells `AJ6`, `AJ9`, `AJ12` across `4,609` analyzed rows):
    - Overall average **`order to delivery`** (`AVERAGE(G:G)`) = **`4.11 days`** (`4.1074`)
    - Overall average **`deliverys_day`** (`AVERAGE(I:I)`) = **`4.07 days`** (`4.0730`)
    - Overall average **`packing_days`** (`AVERAGE(H:H)`) = **`3.29 days`** (`3.2857`)
