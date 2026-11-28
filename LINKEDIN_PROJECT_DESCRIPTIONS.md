# LinkedIn Project Showcase Descriptions (`LINKEDIN_PROJECT_DESCRIPTIONS.md`)

Use these ready-to-publish project descriptions in your LinkedIn **Projects** or **Featured** section and in LinkedIn feed posts. All claims are grounded in verified queries and real learning outcomes without exaggerated production claims.

## 1. E-Commerce Order, Returns & Payment Gateway Reconciliation (MySQL 8.0 & Excel BI)
- **Project Title**: E-Commerce Marketplace Order, Returns & Payment Reconciliation Analysis (MySQL 8.0)
- **Short Introduction**: Built a normalized MySQL 8.0 analytical warehouse and SQL query suite to reconcile 4,807 quarterly e-commerce order lines against monthly return/RTO reports and forward/reverse payment gateway settlement ledgers.
- **Problem Addressed**: Marketplace sellers receive fragmented monthly CSV reports (order reports, 147-column order flow logs, return reports, and separate forward/reverse settled and unsettled payment gateway CSVs) with inconsistent delimiters (`;` vs `,`) and text-formatted dates, making it difficult to track unsettled payouts and return drivers.
- **Database Design**: Designed a 4-table relational reconciliation schema (`order_master`, `returns_report`, `pg_settlement_ledger`, `non_order_settlements`) indexed on `order_line_id` (`BIGINT`) and `order_release_id`.
- **SQL Concepts**: `UNION ALL` partition consolidation, `STR_TO_DATE` / `DATETIME` type normalization, `DATEDIFF` & `TIMESTAMPDIFF` SLA calculations, `LAG()` month-over-month revenue growth, `LEFT JOIN` settlement reconciliation, and `CASE` conditional pivoting.
- **Queries Implemented**: Monthly revenue and MoM growth rate (`+31.82%` in Feb, `+65.19%` in Mar), brand/category profitability leaderboard, return vs. courier RTO breakdown, packing/transit/delivery SLA turnaround, and delivered-but-unsettled payment audit.
- **Analysis Performed**: Identified that fit and sizing reasons account for `57.58%` of customer returns (`414 / 719` March customer returns), quantified `4.11 days` average order-to-delivery turnaround (`3.29 days` packing SLA), and reconciled forward settled (`₹1,439,583.21`) vs. forward unsettled (`₹895,842.83`) payment exposure across Q1.
- **What I Learned**: Learned how to translate a 9-sheet, 47-PivotTable Excel analysis workbook into repeatable, indexed MySQL 8.0 queries and how to build synthetic public test datasets to protect commercial data privacy on GitHub.
- **GitHub Link Placeholder**: `https://github.com/<your-username>/MySQL-Learning-Projects/tree/main/projects/07-ecommerce-payment-reconciliation`
- **Suggested Screenshots**:
  1. Mermaid ER diagram of the 4-table reconciliation schema.
  2. Query output of the End-to-End Order-to-Cash PG Reconciliation query (`analysis.sql`).
  3. Monthly MoM Growth & SLA turnaround result grid in MySQL Workbench.

## 2. Data Cleaning & Bank Customer Churn Analysis (MySQL 8.0)
- **Project Title**: Non-Destructive SQL Data Cleaning Pipeline & 9,999-Row Bank Customer Churn Study
- **Short Introduction**: Developed a non-destructive MySQL 8.0 data cleaning workflow to fix duplicate employee records, domain typos, and spreadsheet-corrupted phone numbers, paired with a multi-factor churn segmentation analysis across 9,999 retail banking customers.
- **Problem Addressed**: Raw tables imported from CSVs often lack primary keys and contain duplicate rows (`20` rows representing `7` unique employees), email typos (`@gmil.com`), and phone numbers turned into negative numbers (`-4912`) by unquoted Excel formula subtraction.
- **Database Design**: Preserved raw staging tables (`employee_records`, `employees_record`, `users`) and generated constraint-enforced cleaned tables (`employee_records_cleaned`, `employees_record_cleaned`) alongside the `customer_records` analytics table (`9,999` rows).
- **SQL Concepts**: `ROW_NUMBER() OVER (PARTITION BY ...)` deduplication, `TRIM`, `REPLACE`, `LOWER`, `CASE` validation, and multi-dimensional cohort aggregation.
- **Queries Implemented**: Business-key duplicate detection, non-destructive deduplication into new primary-key tables, contact field standardization, and churn rate segmentation by Geography, Age bracket, Credit Score tier, and Active Membership.
- **Analysis Performed**: Reduced `20` duplicate employee records to `7` canonical rows and discovered across `9,999` bank customers (`20.38%` overall churn) that customers in Germany experience `32.44%` churn (`814 / 2,509`) — roughly double the churn rate of France (`16.17%`) and Spain (`16.68%`).
- **What I Learned**: Learned how to clean dirty datasets without destroying audit provenance and how to diagnose root causes of CSV/Excel import corruption.
- **GitHub Link Placeholder**: `https://github.com/<your-username>/MySQL-Learning-Projects/tree/main/projects/06-customer-data-cleaning`
- **Suggested Screenshots**:
  1. Before-and-after comparison of `zero_employee_records` (20 rows) vs `employee_records_cleaned` (7 rows).
  2. Geographic and Age-Cohort Churn Rate result table.

## 3. Employee Management, Org Hierarchy & Compensation Analysis (MySQL 8.0)
- **Project Title**: Employee Hierarchy & Departmental Salary Analytics (MySQL 8.0)
- **Short Introduction**: Built an HR compensation and organizational hierarchy analytics project combining classroom HR schemas with a 10,291-row public-sector salary dataset across 42 departments.
- **Problem Addressed**: Answering workforce compensation questions requires handling tied salaries fairly, traversing multi-level manager hierarchies, and detecting employees assigned to unmapped department codes (`dept_id = 40`).
- **Database Design**: Normalized `departments` and `employees` tables with self-referencing `manager_id` foreign keys, plus the 10,291-row `es` payroll benchmark table.
- **SQL Concepts**: `SELF JOIN`, `WITH RECURSIVE` CTEs, Window Functions (`ROW_NUMBER`, `RANK`, `DENSE_RANK`, `AVG() OVER()`), Correlated Subqueries, and `LEFT JOIN` orphan detection.
- **Queries Implemented**: Recursive org-chart path builder, tie-safe salary rankings per department, second-highest distinct salary lookup, above-department-average earners, and 42-department payroll rollups (`HAVING COUNT(*) >= 200`).
- **Analysis Performed**: Verified department pay benchmarks across `10,291` records (average base salary `$90,312.17`) and identified 2 employees assigned to an unmapped department (`dept_id = 40`) that an `INNER JOIN` would silently drop.
- **What I Learned**: Mastered the exact behavioral difference between `ROW_NUMBER()`, `RANK()`, and `DENSE_RANK()` when salaries are tied, and when to use window functions instead of correlated subqueries.
- **GitHub Link Placeholder**: `https://github.com/<your-username>/MySQL-Learning-Projects/tree/main/projects/01-employee-salary-analysis`
- **Suggested Screenshots**:
  1. Recursive CTE output showing `reporting_chain` (`Rahul -> Amit -> Neha -> Pooja`).
  2. Side-by-side comparison of `ROW_NUMBER`, `RANK`, and `DENSE_RANK` on tied departmental salaries.

## 4. Restaurant and Food Delivery Database (MySQL 8.0)
- **Project Title**: Multi-Table Restaurant & Food Delivery Database Analysis
- **Short Introduction**: Modeled a 6-table food delivery database (`customers`, `restaurants`, `menu_items`, `orders`, `order_items`, `delivery_partners`) and built SQL reconciliation queries to impute missing order header totals from line-item records.
- **Problem Addressed**: In operational order tables, header-level `total_amount` or `delivery_partner_id` fields can be `NULL` while order items exist in child tables.
- **Database Design**: 6 interconnected tables (120 rows total) including a self-referencing customer referral key (`referral_id -> customer_id`) and an `order_items` junction table.
- **SQL Concepts**: 6-table `INNER` and `LEFT` joins, `SELF JOIN` referral networks, CTE line-item aggregation, and `COALESCE` header total imputation.
- **Queries Implemented**: Order header vs. line-item total reconciliation, cuisine and city revenue leaderboard, customer referral tree summary, and unassigned delivery partner audit.
- **Analysis Performed**: Reconciled 7 orders with `total_amount IS NULL` by aggregating their `order_items` (`quantity * price - COALESCE(discount, 0)`) and identified 6 orders awaiting delivery partner assignment.
- **What I Learned**: Learned how to prevent `1:N` join fan-out by pre-aggregating line items in a CTE before joining to order headers.
- **GitHub Link Placeholder**: `https://github.com/<your-username>/MySQL-Learning-Projects/tree/main/projects/02-restaurant-delivery-database`
- **Suggested Screenshots**:
  1. 6-table Mermaid ER diagram.
  2. Reconciled Order Header vs. Line-Item output grid.

## 5. E-Commerce Order & Cascading Delivery Management (MySQL 8.0)
- **Project Title**: Relational Order Management & Cascading Foreign-Key Delivery Tracker
- **Short Introduction**: Designed and audited a multi-platform delivery schema (`Swiggy` and `Zomato` order flows) enforcing `ON DELETE CASCADE` and `ON DELETE SET NULL` referential integrity.
- **Problem Addressed**: Preventing orphan order items when orders are deleted while preserving historical delivery records when delivery partners leave, and auditing status mismatches between `orders` and `deliveries`.
- **Database Design**: 5-table relational schema (`customers`, `orders`, `order_items`, `deliveries`, `delivery_partners`) with explicit cascading foreign keys.
- **SQL Concepts**: `FOREIGN KEY` (`ON DELETE CASCADE`, `ON DELETE SET NULL`), `AUTO_INCREMENT`, `NOT EXISTS` vs `NOT IN` null handling, and cross-table status validation.
- **Queries Implemented**: Platform revenue breakdown, inactive customer detection (`NOT EXISTS`), orphan order check, and order-vs-delivery status conflict detector.
- **Analysis Performed**: Detected 3 critical status conflicts in the un-constrained practice variant (`a06_orders` vs `a06_deliveries`), including an order (`order_id = 110`) marked `'Cancelled'` in `orders` but `'Delivered'` in `deliveries`.
- **What I Learned**: Learned why `NOT IN` fails silently when the subquery contains `NULL` values (`a03_orders`) and how cascading foreign key actions protect relational consistency.
- **GitHub Link Placeholder**: `https://github.com/<your-username>/MySQL-Learning-Projects/tree/main/projects/03-ecommerce-order-management`
- **Suggested Screenshots**:
  1. Cross-table order-vs-delivery status conflict audit output.

## 6. Banking Ledger & Transaction KYC Audit Database (MySQL 8.0)
- **Project Title**: Retail Banking Ledger, Payment Gateway & KYC Compliance Audit
- **Short Introduction**: Built a 4-table banking transaction audit suite tracking customer KYC verification, savings/current account balances, merchant payouts, and failed debit transactions.
- **Problem Addressed**: Detecting orphan merchant references (`merchant_id = 204`) that cause `INNER JOIN` reports to understate transaction volumes, and identifying unverified (`Pending` KYC) customers executing debit transactions.
- **Database Design**: `customer` (10 rows), `accounts` (8 rows), `merchants` (6 rows), and `transactions` (10 rows).
- **SQL Concepts**: `LEFT JOIN` referential integrity auditing, `SUM(CASE WHEN ...)` status pivoting, KYC compliance filtering, and ACID transactional fund transfers.
- **Queries Implemented**: Account ledger summary, orphan merchant detector, Pending-KYC transaction audit, and merchant gateway success/failure scorecard.
- **Analysis Performed**: Uncovered `₹4,500.00` in transactions referencing an unregistered merchant (`merchant_id = 204` on transactions `304` and `310`) and identified `₹10,500.00` in settled debits from accounts with `kyc_status = 'Pending'`.
- **What I Learned**: Learned why financial audit queries must use `LEFT JOIN` rather than `INNER JOIN` when foreign key constraints were not enforced at data entry.
- **GitHub Link Placeholder**: `https://github.com/<your-username>/MySQL-Learning-Projects/tree/main/projects/04-banking-transaction-database`
- **Suggested Screenshots**:
  1. Orphan merchant audit query output alongside the merchant gateway scorecard.

## 7. Retail & Regional Sales Unit-Economics Analysis (MySQL 8.0)
- **Project Title**: Regional Retail Sales & Unit-Economics Margin Analysis
- **Short Introduction**: Analyzed product category profitability, sales representative productivity, and online vs. offline channel performance across regional retail datasets.
- **Problem Addressed**: Computing true net profit margins (`(Sales_Amount - Discount) - (Quantity_Sold * Unit_Cost)`) and avoiding `NULL` arithmetic pitfalls when discount fields are nullable.
- **Database Design**: `sales_data` (`zero_sales_data`), `store_sales` (`a01_store_sales`), and `employee_sales` (`a01_employee_sales`).
- **SQL Concepts**: Unit-economics SQL expressions, `COALESCE` null-safe discount math, `CHECK (amount > 0)` constraints, and window running totals (`SUM() OVER()`).
- **Queries Implemented**: Category gross-to-net margin breakdown, sales rep scorecard, channel/payment matrix, loyalty tier summary, and chronological running totals.
- **Analysis Performed**: Verified `₹387,800.00` gross sales, `₹18,900.00` discounts, `₹280,000.00` COGS, and `₹88,900.00` net profit (`24.10%` net margin), showing that while `Electronics` generated the highest absolute profit (`₹50,000.00`), `Clothing` achieved the highest net margin percentage (`38.02%`).
- **What I Learned**: Learned how a single `NULL` in a discount column nullifies `order_amount - discount` unless wrapped in `COALESCE(discount, 0)`.
- **GitHub Link Placeholder**: `https://github.com/<your-username>/MySQL-Learning-Projects/tree/main/projects/05-sales-data-analysis`
- **Suggested Screenshots**:
  1. Category Unit-Economics Margin table and chronological running total output.
