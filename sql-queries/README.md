# SQL Query Library (`sql-queries/`)

## 1. Provenance & Phase 3 Original Query Preservation Note

As documented in **[PROJECT_AUDIT.md](../documentation/PROJECT_AUDIT.md)**:
- All 69 `.sql` files in the source archive `a01_the.zip` are **MySQL Workbench database dumps** (`CREATE TABLE` + `INSERT INTO`).
- No standalone handwritten `SELECT` query files were present in the original archive.
- In strict compliance with Phase 3 & Section 23:
  1. All original DDL definitions and inserted datasets are preserved unaltered.
  2. Every query below is explicitly documented using the **12-point Phase 3 Query Documentation Format** and clearly identified as a **Newly Developed Query Exercise / Schema Improvement** built directly on the archive's actual tables and verified against the real data.

## 2. Complete 20-Category Query Library Index

| Query ID | Query Title & Folder Link | Original Source File | Database & Table(s) | Primary SQL Concepts | Difficulty |
| :---: | :--- | :--- | :--- | :--- | :---: |
| `Q01` | [Database Inspection & Metadata Discovery](./01-database-basics/README.md) | `a01_products.sql` | `a01.products` | SHOW DATABASES, USE, SHOW TABLES, DESCRIBE | **Beginner** |
| `Q02` | [DDL Table Creation & Constraint Enhancement](./02-table-operations/README.md) | `a01_employee.sql` | `a01.employee` | CREATE TABLE, ALTER TABLE, ADD PRIMARY KEY, MODIFY COLUMN | **Beginner** |
| `Q03` | [Safe Transactional DML Operations](./03-insert-update-delete/README.md) | `a01_customers.sql` | `a01.customers` | INSERT INTO, UPDATE, DELETE, START TRANSACTION, COMMIT | **Beginner** |
| `Q04` | [Multi-Condition Filtering & NULL Detection](./04-select-filtering/README.md) | `a03_employees.sql` | `a03.employees` | SELECT, WHERE, IN, BETWEEN, LIKE, IS NULL | **Beginner** |
| `Q05` | [Top-N Leaderboard & Paginated Catalog Query](./05-sorting-and-limiting/README.md) | `a01_products.sql` | `a01.products` | ORDER BY, LIMIT, OFFSET | **Beginner** |
| `Q06` | [Departmental Compensation Summary & NULL-Safe Aggregations](./06-aggregate-functions/README.md) | `a01_es.sql` | `a01.es` | COUNT, SUM, AVG, MIN, MAX, ROUND | **Intermediate** |
| `Q07` | [High-Volume Department Filtering with GROUP BY and HAVING](./07-group-by-having/README.md) | `a01_es.sql` | `a01.es` | GROUP BY, HAVING vs WHERE | **Intermediate** |
| `Q08` | [Payment Gateway Status Pivoting & Discount Fallback Logic](./08-case-conditional-logic/README.md) | `a04_transactions.sql` | `a04.transactions` | CASE WHEN, SUM(CASE), COALESCE, NULLIF | **Intermediate** |
| `Q09` | [Multi-Table E-Commerce & Restaurant Delivery Joins](./09-joins/README.md) | `a02_orders.sql` | `a02 (customers, restaurants, orders, order_items, menu_items, delivery_partners)` | INNER JOIN, LEFT JOIN, SELF JOIN | **Intermediate** |
| `Q10` | [Correlated Subqueries & Anti-Join with NOT EXISTS](./10-subqueries/README.md) | `a06_employees.sql` | `a06.employees, a03.customers, a03.orders` | Correlated Subquery, NOT EXISTS | **Intermediate** |
| `Q11` | [Consolidating Monthly Partition Tables with UNION ALL](./11-union/README.md) | `myntra_orj.sql` | `myntra (orj, orf, orm)` | UNION ALL vs UNION | **Intermediate** |
| `Q12` | [Multi-Stage CTE Pipeline & Recursive Org Hierarchy](./12-ctes/README.md) | `a04_employee.sql` | `a04.employee, zero.customer_records` | WITH, Multiple CTEs, WITH RECURSIVE | **Advanced** |
| `Q13` | [Departmental Salary Ranking, Running Totals & MoM Growth](./13-window-functions/README.md) | `a06_employees.sql` | `a06.employees, zero.sales_data` | ROW_NUMBER, RANK, DENSE_RANK, LAG, SUM() OVER() | **Advanced** |
| `Q14` | [Text Standardization, Domain Repair & SKU Parsing](./14-string-functions/README.md) | `zero_employees_record.sql` | `zero.employees_record, a06.rrm` | TRIM, REPLACE, UPPER, LOWER, SUBSTRING_INDEX, LEFT | **Intermediate** |
| `Q15` | [Order-to-Delivery SLA Turnaround & Day-of-Week Analysis](./15-date-functions/README.md) | `myntra_order_master.sql` | `myntra.order_master` | DATEDIFF, TIMESTAMPDIFF, MONTHNAME, DAYNAME, DATE_FORMAT | **Intermediate** |
| `Q16` | [Non-Destructive Deduplication & Anomaly Remediation](./16-data-cleaning/README.md) | `zero_employee_records.sql` | `zero.employee_records, a06.users` | ROW_NUMBER() Deduplication, CASE Validation, TRIM | **Advanced** |
| `Q17` | [Reusable Analytical Views for Marketplace & Banking KPIs](./17-views/README.md) | `myntra_order_master.sql` | `myntra.order_master, a04.transactions` | CREATE OR REPLACE VIEW | **Advanced** |
| `Q18` | [Index Design, Sargable Predicates & EXPLAIN Execution Plans](./18-indexes-and-optimization/README.md) | `myntra_order_master.sql` | `myntra.order_master, zero.customer_records` | CREATE INDEX, EXPLAIN, Sargability, Covering Index | **Advanced** |
| `Q19` | [ACID Banking Transfer & Order Cancellation Rollback](./19-transactions/README.md) | `a04_accounts.sql` | `a04.accounts, a04.transactions` | START TRANSACTION, SAVEPOINT, COMMIT, ROLLBACK | **Advanced** |
| `Q20` | [End-to-End Marketplace Return Rate & Payment Reconciliation](./20-advanced-sql/README.md) | `myntra_order_master.sql` | `myntra.order_master, a06.rrm` | CTEs, Window Functions, LEFT JOIN Reconciliation, Conditional Ratios | **Advanced** |
