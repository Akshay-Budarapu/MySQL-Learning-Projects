# Complete Archive Audit (`a01_the.zip`)

## 1. Executive Summary & Verified File Counts

This document records the complete forensic audit of the supplied source archive `a01_the.zip` conducted prior to extracting projects or authoring supplementary SQL scripts.

| Metric | Initial Prompt Reference | Verified Extracted Count | Verification Notes |
| :--- | :--- | :--- | :--- |
| **SQL Files (`.sql`)** | 69 | **69** | All 69 files are MySQL Workbench `mysqldump` 10.13 (MySQL Server 8.0.44, Win64) table/routine exports across 9 database schemas (`a01`, `a02`, `a03`, `a04`, `a05`, `a06`, `myntra`, `sys`, `zero`). |
| **CSV Datasets (`.csv`)** | 25 | **25** | 1 root semicolon-delimited file (`order_master.csv`) + 24 comma-delimited monthly files across `Jan/` (8), `Feb/` (8), and `March/` (8). |
| **Excel Workbooks (`.xlsm`)** | 1 | **1** | `Book2.xlsm` (6,516,422 bytes; 9 visible worksheets, 47 PivotTables across 4 PivotCaches, 74 Charts, 8 Slicers, and `xl/vbaProject.bin`). |
| **Total Files** | 95 | **95** | 100% match verified. |

### Key Honest Audit Findings (Original Work vs. Supplementary Material)

1. **Nature of the 69 `.sql` Files**:
   - **All 69 `.sql` files are MySQL Workbench database dumps** containing `DROP TABLE IF EXISTS`, `CREATE TABLE`, and `INSERT INTO ... VALUES` statements (except `a01_customers.sql`, `a01_sales.sql`, and `a01_students.sql`, which have 0 rows, and `sys_routines.sql`, which is an empty routine dump from the built-in MySQL `sys` schema).
   - **Zero original handwritten `SELECT`, `UPDATE`, or `DELETE` query scripts exist inside the `.sql` files.** Earlier automated keyword scans flagging `UPDATE` and `DELETE` in `a05_orders.sql`, `a05_order_items.sql`, and `a05_deliveries.sql` were confirmed to be `ON DELETE CASCADE ON UPDATE CASCADE` and `ON DELETE SET NULL ON UPDATE CASCADE` clauses inside foreign key definitions, and `ON UPDATE CURRENT_TIMESTAMP` in `sys_sys_config.sql`.
   - In accordance with Phase 3 & Section 23 (Strict Rules), **no newly written SQL queries are falsely claimed as original queries**. Instead, all original database schemas, constraints, and datasets are preserved verbatim, and a full library of verified analytical, data-cleaning, and interview queries has been developed on top of the actual tables and clearly labeled as **Newly Developed / Supplementary Examples**.
2. **Original Analytical Work Present in the Archive**:
   - While standalone `SELECT` query files were not exported from MySQL Workbench, the archive **does** demonstrate substantial original data engineering and analytical work by Akshay Budarapu:
     - **Relational Schema Evolution (`a01` -> `a06`)**: Progression from single unconstrained tables (`a01_employee`) to multi-table schemas (`a02_*`), basic foreign keys (`a03_o`, `a04_orders`, `a04_order_items`, `a04_employee`), cascading referential integrity actions (`a05_orders`, `a05_order_items`, `a05_deliveries`), and `AUTO_INCREMENT` primary keys (`a06_*`).
     - **Marketplace ETL & Feature Engineering (`myntra_order_init` -> `myntra_order_master`)**: Consolidating January (`myntra_orj`, 1,057 rows), February (`myntra_orf`, 1,389 rows), and March (`myntra_orm`, 2,520 rows) into `myntra_order_init` (4,966 rows), filtering/transforming into `myntra_order_master` (4,807 rows), converting text timestamps into native `DATETIME` columns (`created_on`, `packed_on`, `fmpu_date`, `inscanned_on`, `shipped_on`, `delivered_on`, `cancelled_on`, `return_creation_date`), and adding derived columns (`order_month`, `discount_percentage`, `profit`).
     - **Workbook BI & KPI Modeling (`Book2.xlsm`)**: Constructing an interactive 9-sheet Excel analytics model (`master` with 4,609 order lines and calculated SLA columns `order to delivery`, `packing_days`, `deliverys_day`; `Book1` housing 47 PivotTables across 6 analytical domains: Order Analysis, Revenue Analysis, Product Analysis, Profitability Analysis, Returns Analysis, and Time Analysis, plus `INDEX`/`MATCH` extrema formulas and 7 dashboard sheets).

## 2. Complete SQL File Inventory (69 Files)

| Filename | Schema (`Database`) | Table Name | Columns | Verified Rows | Primary Key | Explicit FKs | Verified Classification |
| :--- | :--- | :--- | :---: | :---: | :--- | :---: | :--- |
| `a01_customers.sql` | `a01` | `customers` | 5 | 0 | `PRIMARY KEY (`ID`)` | 0 | 3. Database structure (DDL-only table dump, 0 rows) |
| `a01_employee.sql` | `a01` | `employee` | 5 | 5 | `None` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a01_employee_sales.sql` | `a01` | `employee_sales` | 9 | 8 | `PRIMARY KEY (`emp_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a01_es.sql` | `a01` | `es` | 8 | 10,291 | `None` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a01_products.sql` | `a01` | `products` | 4 | 19 | `PRIMARY KEY (`product_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a01_sales.sql` | `a01` | `sales` | 2 | 0 | `PRIMARY KEY (`sale_id`)` | 0 | 3. Database structure (DDL-only table dump, 0 rows) |
| `a01_store_sales.sql` | `a01` | `store_sales` | 9 | 8 | `None` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a01_students.sql` | `a01` | `students` | 5 | 0 | `PRIMARY KEY (`student_id`)` | 0 | 3. Database structure (DDL-only table dump, 0 rows) |
| `a01_the.sql` | `a01` | `the` | 5 | 11 | `None` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a02_customers.sql` | `a02` | `customers` | 6 | 20 | `PRIMARY KEY (`customer_id`)` | 0 | 1. Database export / 6. Database project table dump |
| `a02_delivery_partners.sql` | `a02` | `delivery_partners` | 6 | 20 | `PRIMARY KEY (`partner_id`)` | 0 | 1. Database export / 6. Database project table dump |
| `a02_menu_items.sql` | `a02` | `menu_items` | 6 | 20 | `PRIMARY KEY (`item_id`)` | 0 | 1. Database export / 6. Database project table dump |
| `a02_order_items.sql` | `a02` | `order_items` | 6 | 20 | `PRIMARY KEY (`order_item_id`)` | 0 | 1. Database export / 6. Database project table dump |
| `a02_orders.sql` | `a02` | `orders` | 6 | 20 | `PRIMARY KEY (`order_id`)` | 0 | 1. Database export / 6. Database project table dump |
| `a02_restaurants.sql` | `a02` | `restaurants` | 6 | 20 | `PRIMARY KEY (`restaurant_id`)` | 0 | 1. Database export / 6. Database project table dump |
| `a03_c.sql` | `a03` | `c` | 4 | 5 | `PRIMARY KEY (`customer_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a03_customers.sql` | `a03` | `customers` | 4 | 8 | `PRIMARY KEY (`customer_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a03_emp.sql` | `a03` | `emp` | 6 | 5 | `PRIMARY KEY (`EmpID`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a03_employee_salaries.sql` | `a03` | `employee_salaries` | 8 | 122 | `None` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a03_employees.sql` | `a03` | `employees` | 8 | 10 | `None` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a03_o.sql` | `a03` | `o` | 4 | 4 | `PRIMARY KEY (`order_id`)` | 1 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a03_order_items.sql` | `a03` | `order_items` | 4 | 5 | `PRIMARY KEY (`item_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a03_orders.sql` | `a03` | `orders` | 4 | 8 | `PRIMARY KEY (`order_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a03_products.sql` | `a03` | `products` | 4 | 4 | `PRIMARY KEY (`product_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a04_accounts.sql` | `a04` | `accounts` | 4 | 8 | `PRIMARY KEY (`account_id`)` | 0 | 1. Database export / 6. Database project table dump |
| `a04_customer.sql` | `a04` | `customer` | 4 | 10 | `PRIMARY KEY (`customer_id`)` | 0 | 1. Database export / 6. Database project table dump |
| `a04_customers.sql` | `a04` | `customers` | 4 | 5 | `PRIMARY KEY (`customer_id`)` | 0 | 1. Database export / 6. Database project table dump |
| `a04_employee.sql` | `a04` | `employee` | 3 | 6 | `PRIMARY KEY (`emp_id`)` | 1 | 1. Database export / 6. Database project table dump |
| `a04_employees.sql` | `a04` | `employees` | 3 | 5 | `PRIMARY KEY (`emp_id`)` | 0 | 1. Database export / 6. Database project table dump |
| `a04_merchants.sql` | `a04` | `merchants` | 2 | 6 | `PRIMARY KEY (`merchant_id`)` | 0 | 1. Database export / 6. Database project table dump |
| `a04_order_items.sql` | `a04` | `order_items` | 4 | 4 | `PRIMARY KEY (`order_item_id`)` | 2 | 1. Database export / 6. Database project table dump |
| `a04_orders.sql` | `a04` | `orders` | 4 | 3 | `PRIMARY KEY (`order_id`)` | 1 | 1. Database export / 6. Database project table dump |
| `a04_products.sql` | `a04` | `products` | 4 | 4 | `PRIMARY KEY (`product_id`)` | 0 | 1. Database export / 6. Database project table dump |
| `a04_transactions.sql` | `a04` | `transactions` | 7 | 10 | `PRIMARY KEY (`transaction_id`)` | 0 | 1. Database export / 6. Database project table dump |
| `a05_customers.sql` | `a05` | `customers` | 4 | 13 | `PRIMARY KEY (`customer_id`)` | 0 | 1. Database export / 6. Database project table dump |
| `a05_deliveries.sql` | `a05` | `deliveries` | 4 | 13 | `PRIMARY KEY (`delivery_id`)` | 2 | 1. Database export / 6. Database project table dump |
| `a05_delivery_partners.sql` | `a05` | `delivery_partners` | 3 | 15 | `PRIMARY KEY (`partner_id`)` | 0 | 1. Database export / 6. Database project table dump |
| `a05_order_items.sql` | `a05` | `order_items` | 5 | 13 | `PRIMARY KEY (`item_id`)` | 1 | 1. Database export / 6. Database project table dump |
| `a05_orders.sql` | `a05` | `orders` | 5 | 13 | `PRIMARY KEY (`order_id`)` | 1 | 1. Database export / 6. Database project table dump |
| `a06_customer.sql` | `a06` | `customer` | 3 | 6 | `PRIMARY KEY (`customer_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a06_customers.sql` | `a06` | `customers` | 4 | 13 | `PRIMARY KEY (`customer_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a06_deliveries.sql` | `a06` | `deliveries` | 4 | 16 | `PRIMARY KEY (`delivery_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a06_delivery_partners.sql` | `a06` | `delivery_partners` | 3 | 15 | `PRIMARY KEY (`partner_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a06_departments.sql` | `a06` | `departments` | 2 | 3 | `PRIMARY KEY (`dept_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a06_dept.sql` | `a06` | `dept` | 2 | 5 | `PRIMARY KEY (`dept_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a06_emp.sql` | `a06` | `emp` | 6 | 10 | `PRIMARY KEY (`emp_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a06_employees.sql` | `a06` | `employees` | 5 | 12 | `None` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a06_order_items.sql` | `a06` | `order_items` | 5 | 17 | `PRIMARY KEY (`item_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a06_order_jan.sql` | `a06` | `order_jan` | 46 | 2,520 | `None` | 0 | 6. Database project (E-commerce marketplace database export) |
| `a06_orders.sql` | `a06` | `orders` | 5 | 16 | `PRIMARY KEY (`order_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a06_orderss.sql` | `a06` | `orderss` | 6 | 11 | `PRIMARY KEY (`order_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a06_products.sql` | `a06` | `products` | 3 | 6 | `PRIMARY KEY (`product_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a06_rrm.sql` | `a06` | `rrm` | 36 | 951 | `None` | 0 | 6. Database project (E-commerce marketplace database export) |
| `a06_students.sql` | `a06` | `students` | 3 | 6 | `PRIMARY KEY (`student_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `a06_users.sql` | `a06` | `users` | 2 | 6 | `PRIMARY KEY (`user_id`)` | 0 | 1. Database export / 4. Data insertion script (Practice table dump) |
| `myntra_order_init.sql` | `myntra` | `order_init` | 46 | 4,966 | `None` | 0 | 6. Database project (E-commerce marketplace database export) |
| `myntra_order_master.sql` | `myntra` | `order_master` | 43 | 4,807 | `None` | 0 | 6. Database project (E-commerce marketplace database export) |
| `myntra_orf.sql` | `myntra` | `orf` | 46 | 1,389 | `None` | 0 | 6. Database project (E-commerce marketplace database export) |
| `myntra_orj.sql` | `myntra` | `orj` | 46 | 1,057 | `None` | 0 | 6. Database project (E-commerce marketplace database export) |
| `myntra_orm.sql` | `myntra` | `orm` | 46 | 2,520 | `None` | 0 | 6. Database project (E-commerce marketplace database export) |
| `sys_routines.sql` | `sys` | `(none - routines dump)` | 0 | 0 | `None` | 0 | 7. System-generated database file (MySQL `sys` schema export) |
| `sys_sys_config.sql` | `sys` | `sys_config` | 4 | 6 | `PRIMARY KEY (`variable`)` | 0 | 7. System-generated database file (MySQL `sys` schema export) |
| `zero_cleandata.sql` | `zero` | `cleandata` | 12 | 2,094 | `None` | 0 | 5. Data cleaning exercise (Database export containing intentional/raw data quality anomalies) |
| `zero_customer_records.sql` | `zero` | `customer_records` | 18 | 9,999 | `None` | 0 | 5. Data cleaning exercise (Database export containing intentional/raw data quality anomalies) |
| `zero_employee.sql` | `zero` | `employee` | 6 | 10 | `PRIMARY KEY (`emp_id`)` | 0 | 5. Data cleaning exercise (Database export containing intentional/raw data quality anomalies) |
| `zero_employee_records.sql` | `zero` | `employee_records` | 6 | 20 | `None` | 0 | 5. Data cleaning exercise (Database export containing intentional/raw data quality anomalies) |
| `zero_employees.sql` | `zero` | `employees` | 6 | 6 | `PRIMARY KEY (`emp_id`)` | 0 | 5. Data cleaning exercise (Database export containing intentional/raw data quality anomalies) |
| `zero_employees_record.sql` | `zero` | `employees_record` | 8 | 8 | `PRIMARY KEY (`emp_id`)` | 0 | 5. Data cleaning exercise (Database export containing intentional/raw data quality anomalies) |
| `zero_sales_data.sql` | `zero` | `sales_data` | 13 | 8 | `PRIMARY KEY (`Sale_ID`)` | 0 | 5. Data cleaning exercise (Database export containing intentional/raw data quality anomalies) |

## 3. Databases & Tables Identified (9 Schemas, 68 Tables)

1. **`a01` (9 tables)**:
   - `customers` (0 rows, PK `ID`), `employee` (5 rows, no PK), `employee_sales` (8 rows, PK `emp_id`), `es` (10,291 rows, public Montgomery County salary dataset), `products` (19 rows, PK `product_id`), `sales` (0 rows, PK `sale_id`, `CHECK (amount > 0)`), `store_sales` (8 rows, no PK), `students` (0 rows, PK `student_id`, `UNIQUE (name)`), `the` (11 rows, no PK).
2. **`a02` (6 tables — Restaurant & Food Delivery System)**:
   - `customers` (20 rows, PK `customer_id`, self-referencing `referral_id`), `restaurants` (20 rows, PK `restaurant_id`), `menu_items` (20 rows, PK `item_id`), `orders` (20 rows, PK `order_id`), `order_items` (20 rows, PK `order_item_id`), `delivery_partners` (20 rows, PK `partner_id`).
3. **`a03` (9 tables — Employee Salaries & E-Commerce Practice)**:
   - `c` (5 rows, PK `customer_id`), `customers` (8 rows, PK `customer_id`), `o` (4 rows, PK `order_id`, explicit FK `customer_id -> customers.customer_id`), `orders` (8 rows, PK `order_id`), `products` (4 rows, PK `product_id`), `order_items` (5 rows, PK `item_id`), `emp` (5 rows, PK `EmpID`, self-referencing `ManagerID`), `employees` (10 rows, no PK), `employee_salaries` (122 rows, subset of `a01.es` for `Department = 'ABS'`).
4. **`a04` (10 tables — Banking Transactions, E-Commerce & Self-Join Hierarchy)**:
   - Banking sub-schema: `customer` (10 rows, PK `customer_id`), `accounts` (8 rows, PK `account_id`), `merchants` (6 rows, PK `merchant_id`), `transactions` (10 rows, PK `transaction_id`).
   - E-commerce sub-schema: `customers` (5 rows, PK `customer_id`), `orders` (3 rows, PK `order_id`, explicit FK `customer_id -> customers.customer_id`), `products` (4 rows, PK `product_id`), `order_items` (4 rows, PK `order_item_id`, explicit FKs to `orders.order_id` and `products.product_id`).
   - Employee hierarchy sub-schema: `employees` (5 rows, PK `emp_id`), `employee` (6 rows, PK `emp_id`, explicit FK `manager_id -> employees.emp_id`).
5. **`a05` (5 tables — Food Delivery Management with Cascading Foreign Keys)**:
   - `customers` (13 rows, PK `customer_id`), `orders` (13 rows, PK `order_id`, FK to `customers` `ON DELETE CASCADE ON UPDATE CASCADE`), `order_items` (13 rows, PK `item_id`, FK to `orders` `ON DELETE CASCADE ON UPDATE CASCADE`), `delivery_partners` (15 rows, PK `partner_id`), `deliveries` (13 rows, PK `delivery_id`, FK to `orders` `ON DELETE CASCADE ON UPDATE CASCADE` and FK to `delivery_partners` `ON DELETE SET NULL ON UPDATE CASCADE`).
6. **`a06` (16 tables — Extended Delivery, HR Departments, Duplicate Practice & Marketplace Imports)**:
   - Delivery variant (with `AUTO_INCREMENT`, without FKs): `customers` (13 rows), `orders` (16 rows), `order_items` (17 rows), `delivery_partners` (15 rows), `deliveries` (16 rows).
   - E-commerce practice: `customer` (6 rows), `products` (6 rows), `orderss` (11 rows).
   - HR practice: `dept` (5 rows, IDs 1–5), `emp` (10 rows, `dept_id` 1–4), `departments` (3 rows, IDs 10, 20, 30), `employees` (12 rows, `dept_id` 10, 20, 30, 40).
   - Window/dedup exercises: `students` (6 rows, marks ranking ties at 92), `users` (6 rows, duplicate emails `abc@gmail.com` and `xyz@gmail.com`).
   - Misplaced Myntra imports: `order_jan` (2,520 rows — actually March order report data), `rrm` (951 rows — March returns report data).
7. **`myntra` (5 tables — E-Commerce Order Lifecycle & Reconciliation)**:
   - `orj` (1,057 rows — January non-cancelled orders), `orf` (1,389 rows — February non-cancelled orders), `orm` (2,520 rows — March non-cancelled orders), `order_init` (4,966 rows — combined Jan+Feb+Mar raw orders), `order_master` (4,807 rows — cleaned & typed master order table).
8. **`sys` (1 table + 1 empty routine file — System-Generated MySQL Files)**:
   - `sys_config` (6 rows — MySQL `sys` schema configuration table), `sys_routines.sql` (0 tables, 0 user procedures — standard MySQL dump header/footer).
9. **`zero` (7 tables — Data Cleaning, Sales Analytics & Bank Customer Churn)**:
   - `cleandata` (2,094 rows — public missing persons dataset with untrimmed strings, leading commas in addresses, and blank dates), `customer_records` (9,999 rows — bank customer churn dataset across France, Germany, Spain), `employee` (10 rows), `employee_records` (20 rows — contains intentional exact duplicate records across `emp_name`, `department`, `city`, `salary`, `joining_date`), `employees` (6 rows — active/inactive employees), `employees_record` (8 rows — contains email domain typo `bobsmith123@gmil.com`, negative/truncated phone numbers `-4912`, `-3393`, `-3171`, and default salary `12000.00`), `sales_data` (8 rows — regional/channel/rep sales data).

## 4. Identified Relationships (Explicit vs. Inferred)

| Schema | Child Table (`Column`) | Parent Table (`Column`) | Relationship Type | Integrity / Orphan Findings |
| :--- | :--- | :--- | :--- | :--- |
| `a03` | `o.customer_id` | `customers.customer_id` | **Explicit FK** (`o_ibfk_1`) | All 4 rows reference valid `customer_id` (1, 2, 3). (Note: `a03.c` also has `customer_id` 1–5). |
| `a04` | `employee.manager_id` | `employees.emp_id` | **Explicit FK** (`employee_ibfk_1`) | Cross-table FK (`employee` references `employees`), plus logical self-reference on `emp_id`. |
| `a04` | `orders.customer_id` | `customers.customer_id` | **Explicit FK** (`orders_ibfk_1`) | All 3 orders reference valid `customer_id` (1, 2). |
| `a04` | `order_items.order_id` | `orders.order_id` | **Explicit FK** (`order_items_ibfk_1`) | All 4 order items reference valid orders (101, 102, 103). |
| `a04` | `order_items.product_id` | `products.product_id` | **Explicit FK** (`order_items_ibfk_2`) | All 4 order items reference valid products (201, 202, 203, 204). |
| `a05` | `orders.customer_id` | `customers.customer_id` | **Explicit FK** (`ON DELETE CASCADE`) | All 13 orders reference valid customers (IDs 1–4, 6–14; ID 5 is absent in both). |
| `a05` | `order_items.order_id` | `orders.order_id` | **Explicit FK** (`ON DELETE CASCADE`) | All 13 items reference valid orders (IDs 101–104, 106–114). |
| `a05` | `deliveries.order_id` | `orders.order_id` | **Explicit FK** (`ON DELETE CASCADE`) | All 13 deliveries reference valid orders. |
| `a05` | `deliveries.partner_id` | `delivery_partners.partner_id` | **Explicit FK** (`ON DELETE SET NULL`) | All 13 deliveries reference valid partners. |
| `a02` | `customers.referral_id` | `customers.customer_id` | **Inferred Self-FK** | 9 customers have a `referral_id` pointing to an existing `customer_id`; 11 have `NULL`. |
| `a02` | `menu_items.restaurant_id` | `restaurants.restaurant_id` | **Inferred FK** | All 20 menu items match valid `restaurant_id` (101–119). |
| `a02` | `orders.customer_id` | `customers.customer_id` | **Inferred FK** | All 20 orders match valid `customer_id` (1–20). |
| `a02` | `orders.restaurant_id` | `restaurants.restaurant_id` | **Inferred FK** | All 20 orders match valid `restaurant_id` (101–120). |
| `a02` | `orders.delivery_partner_id` | `delivery_partners.partner_id` | **Inferred FK** | 14 orders match valid `partner_id` (201–214); 6 orders have `NULL` partner (unassigned/pending). |
| `a02` | `order_items.order_id` & `item_id` | `orders.order_id` & `menu_items.item_id` | **Inferred FK** | All 20 rows match valid `order_id` (1001–1019) and `item_id` (1–20). |
| `a03` | `orders.customer_id` | `customers.customer_id` | **Inferred FK** | 6 orders match `customers` (1, 2, 3, 4, 6); **2 orders (`105`, `107`) have `customer_id IS NULL`**; customers `5` (Karan), `7` (Rohit), `8` (Anjali) have 0 orders. |
| `a03` | `order_items.order_id` & `product_id` | `orders.order_id` & `products.product_id` | **Inferred FK** | Matches `order_id` (101–104) and `product_id` (201–204). |
| `a04` | `accounts.customer_id` | `customer.customer_id` | **Inferred FK** | Accounts 101–108 match `customer_id` 1–8; customers `9` (Anjali Verma) and `10` (Rohit Jain) have no accounts. |
| `a04` | `transactions.account_id` | `accounts.account_id` | **Inferred FK** | All 10 transactions match valid `account_id` (101–108). |
| `a04` | `transactions.merchant_id` | `merchants.merchant_id` | **Inferred FK (with orphan!)** | 8 transactions match valid merchants (`201`, `202`, `203`, `205`, `206`), but **transactions `304` and `310` reference `merchant_id = 204`, which does not exist in `a04_merchants`** (where Zomato has ID `9` instead of `204`). |
| `a06` | `emp.dept_id` | `dept.dept_id` | **Inferred FK** | `emp.dept_id` (1–4) matches `dept.dept_id` (1–5); Department `5` (`Operations`) has 0 employees. |
| `a06` | `employees.dept_id` | `departments.dept_id` | **Inferred FK (with orphan!)** | Employees in `dept_id` 10, 20, 30 match `departments`, while **employees `111` (Arjun) and `112` (Meera) have `dept_id = 40`, which is missing from `a06_departments`** (intentional `LEFT JOIN` / `RIGHT JOIN` exercise). |
| `myntra` / `a06` | `rrm.order_line_id` / `order_id` | `order_master.order_line_id` / `order_release_id` | **Inferred Marketplace Key** | Joins forward order lines to returns (`Mdirect_return_report`) and PG settlement reports (`order_release_id`, `order_line_id`, `seller_order_id`). |

## 5. Missing Dependencies, Duplicates & Filename Discrepancies

1. **Misleading Filename — `a06_order_jan.sql`**:
   - Despite the table and file name `a06_order_jan.sql`, its 2,520 rows cover **`2026-03-01` to `2026-03-31`** (with dump timestamp `2026-08-02`) and are an exact row-for-row copy of `myntra_orm.sql` (March orders), exported into database `a06`.
2. **Duplicate / Subset Datasets**:
   - `a03_employee_salaries.sql` (122 rows) is an exact single-department subset (`Department = 'ABS'`, Alcohol Beverage Services) of `a01_es.sql` (10,291 rows across 42 departments).
   - `a06_rrm.sql` (951 rows) is the SQL table import of `March/Mdirect_return_report March.csv` (951 rows).
   - `myntra_order_init.sql` (4,966 rows) is the exact union of `myntra_orj.sql` (1,057 rows, Jan) + `myntra_orf.sql` (1,389 rows, Feb) + `myntra_orm.sql` (2,520 rows, Mar).
   - `myntra_order_master.sql` (4,807 rows) is the SQL table equivalent of `order_master.csv` (4,807 rows, semicolon-delimited).
   - `a06_customers.sql`, `a06_orders.sql`, `a06_order_items.sql`, `a06_deliveries.sql`, and `a06_delivery_partners.sql` are un-constrained (`AUTO_INCREMENT`) variants of `a05_customers.sql`–`a05_delivery_partners.sql`, with 3 additional orders (`105`, `115`, `116`) added in `a06` to test status mismatches (e.g., `order_id = 110` is `Cancelled` in `a06_orders` but `Delivered` in `a06_deliveries`; `order_id = 115` is `Delivered` in `a06_orders` but `Pending` in `a06_deliveries`).
3. **System Files Mistakenly Exported**:
   - `sys_routines.sql` and `sys_sys_config.sql` are exports from MySQL Server's internal `sys` schema and are excluded from learning projects (documented for provenance only).
