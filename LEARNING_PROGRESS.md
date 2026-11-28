# Real Learning Journey & Concept Provenance Tracker (`LEARNING_PROGRESS.md`)

In accordance with Phase 19 & Section 23 (Strict Rules), this tracker honestly classifies every SQL and database concept in the repository into five provenance categories so that your portfolio accurately represents your real learning journey.

## 1. Demonstrated in Original Archive Files
These concepts were directly present in the original `.sql` dumps, `.csv` datasets, or `Book2.xlsm` workbook inside `a01_the.zip`:
- **Database & Table Creation (`CREATE TABLE`, `DROP TABLE IF EXISTS`, `ENGINE=InnoDB`, `utf8mb4_0900_ai_ci`)**: Present across all 68 user tables in `a01`–`a06`, `zero`, and `myntra`.
- **Multi-Row `INSERT INTO ... VALUES` Data Loading**: Present across 65 populated table dumps.
- **Core Data Types (`INT`, `BIGINT`, `SMALLINT`, `DECIMAL`, `DOUBLE`, `VARCHAR`, `CHAR`, `TEXT`, `MEDIUMTEXT`, `DATE`, `DATETIME`, `TIMESTAMP`)**: Present across the 68 tables.
- **`PRIMARY KEY` Constraints**: Present in `a01_customers`, `a01_employee_sales`, `a01_products`, `a01_sales`, `a01_students`, `a02_*` (all 6 tables), `a03_c`, `a03_customers`, `a03_emp`, `a03_o`, `a03_order_items`, `a03_orders`, `a03_products`, `a04_*` (all 10 tables), `a05_*` (all 5 tables), `a06_*` (13 tables), `zero_employee`, `zero_employees`, `zero_employees_record`, and `zero_sales_data`.
- **`FOREIGN KEY` Constraints (Basic & Cascading)**:
  - Basic `FOREIGN KEY`: `a03_o.sql`, `a04_employee.sql`, `a04_orders.sql`, `a04_order_items.sql`.
  - Cascading `FOREIGN KEY` (`ON DELETE CASCADE ON UPDATE CASCADE` & `ON DELETE SET NULL ON UPDATE CASCADE`): `a05_orders.sql`, `a05_order_items.sql`, `a05_deliveries.sql`.
- **`UNIQUE`, `NOT NULL`, `DEFAULT`, `CHECK`, and `AUTO_INCREMENT` Constraints**:
  - `UNIQUE KEY`: `a01_students.sql` (`UNIQUE KEY name (name)`).
  - `CHECK`: `a01_sales.sql` (`CHECK ((amount > 0))`).
  - `DEFAULT` expression: `zero_employees_record.sql` (`DEFAULT (12000.00)`).
  - `AUTO_INCREMENT`: `a06_customers.sql`, `a06_orders.sql`, `a06_order_items.sql`, `a06_deliveries.sql`, `a06_delivery_partners.sql`, `zero_employees_record.sql`.
- **Multi-Table Relational Schema Design**: Designed multi-table schemas for Restaurant Delivery (`a02_*`), E-Commerce (`a03_*`, `a04_*`, `a05_*`, `a06_*`), Banking (`a04_*`), and Employee-Manager hierarchies (`a03_emp`, `a04_employee`, `a06_emp`).
- **Marketplace ETL Consolidation & Feature Engineering**: Consolidated `myntra_orj` (Jan) + `myntra_orf` (Feb) + `myntra_orm` (Mar) into `myntra_order_init` (`4,966` rows), and cleaned/transformed it into `myntra_order_master` (`4,807` rows) with typed `DATETIME` columns and derived `order_month`, `discount_percentage`, and `profit` columns.
- **Business Intelligence KPI & Pivot Modeling (`Book2.xlsm`)**: Built SLA turnaround metrics (`packing_days`, `deliverys_day`, `order to delivery`), summary KPI formulas, `INDEX`/`MATCH` extrema lookups, and 47 PivotTables across 6 analytical zones.

## 2. Extracted and Documented
- **Complete 68-Table Data Dictionary**: Extracted every exact column definition, key, and constraint into `database-design/data-dictionaries/complete_data_dictionary.md`.
- **7 Domain Database Projects**: Extracted from the 9 schemas and 25 CSVs into `projects/01-*` through `projects/07-*`.
- **Explicit vs. Inferred ER Diagrams**: Documented in `database-design/er-diagrams/er_diagrams_all_projects.md`.
- **Data Quality & Referential Integrity Anomalies**: Documented the exact duplicate groups in `zero_employee_records` & `a06_users`, domain/phone anomalies in `zero_employees_record`, orphan `merchant_id = 204` in `a04_transactions`, unmapped `dept_id = 40` in `a06_employees`, and status conflicts in `a06_orders` vs `a06_deliveries`.

## 3. Improved or Enhanced
- **Added Missing Primary Keys & Foreign Keys**: Upgraded unconstrained tables (`a01_employee`, `a03_employees`, `a06_employees`, `myntra.order_master`, `a02_*`) in cleaned project schemas without altering original dumps.
- **Replaced Floating-Point `DOUBLE` with `DECIMAL(12,2)`**: Applied to financial columns in cleaned project schemas.
- **Translated `Book2.xlsm` PivotTable Analyses into Pure MySQL 8.0 Queries**: Implemented all 6 analytical zones of `Book2.xlsm` as reproducible SQL queries in Project 07.
- **Privacy Sanitization & Synthetic Data Engineering**: Protected confidential commercial records (restricted commercial seller data) and personal addresses (`zero_cleandata`) by building schema-faithful synthetic CSVs in `datasets/synthetic/`.

## 4. Newly Developed Supplementary Examples
Because the original `.sql` files in `a01_the.zip` were `mysqldump` table exports containing no standalone `SELECT` query scripts, the following query scripts were newly authored on top of the archive's actual tables and verified against the real data:
- All `SELECT`, `WHERE`, `GROUP BY`, `HAVING`, `CASE`, `JOIN`, Subquery, `UNION`, CTE (`WITH` / `WITH RECURSIVE`), Window Function (`ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG`, `LEAD`), String/Date, and Data Cleaning query scripts in `learning/`, `sql-queries/`, `projects/*/analysis.sql`, and `sql-interview-preparation/`.
- **Module 19 (`EXPLAIN` & Composite Index Design)**, **Module 20 (Transactions, ACID, `GRANT`/`REVOKE`, Prepared Statements)**, **Module 21 (Stored Procedures, Functions, Triggers, Scheduled Events)**, and **Module 22 (Views, Temporary Tables, Generated Columns, JSON Functions)**.

## 5. Not Demonstrated in Original Archive (Flagged for Ongoing Practice)
- Handwritten standalone `.sql` query scripts saved prior to `mysqldump` export (all queries in the original archive were either run interactively in MySQL Workbench without saving `.sql` query tabs or performed in Excel `Book2.xlsm`).
- User-defined Stored Procedures, Functions, Triggers, Views, and Events (covered via clearly labeled supplementary examples in Modules 21–22).
- Partitioned InnoDB tables (`PARTITION BY RANGE`), Full-Text Search (`FULLTEXT` indexes), and Spatial (`GEOMETRY`) data types.
