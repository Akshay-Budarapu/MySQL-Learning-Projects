# MySQL Learning Roadmap (Beginner to Advanced)

## 1. Curriculum Structure

This repository organizes MySQL mastery into **22 progressive modules** across 4 stages, directly linking theoretical concepts to the actual tables and projects in this portfolio.

| Stage | Modules | Core Focus | Practical Portfolio Connection |
| :--- | :--- | :--- | :--- |
| **Stage 1: Foundations & Schema Setup** | Modules 01–06 | RDBMS concepts, MySQL Workbench, Data Types, DDL (`CREATE`/`ALTER`/`DROP`), Command Categories (`DDL`/`DML`/`DQL`/`DCL`/`TCL`), Constraints & Keys (`PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `CHECK`, `AUTO_INCREMENT`) | Schemas `a01` (`customers`, `sales`, `students`, `products`) and `a05` (cascading foreign keys) |
| **Stage 2: Core Querying & Aggregations** | Modules 07–10 | DML (`INSERT`/`UPDATE`/`DELETE`), `SELECT` & Filtering (`WHERE`, `IN`, `BETWEEN`, `LIKE`, `IS NULL`), Aggregations (`COUNT`, `SUM`, `AVG`, `GROUP BY`, `HAVING`), Conditional Logic (`CASE`, `COALESCE`, `IFNULL`, `NULLIF`) | Project 01 (`employee`, `es`), Project 02 (`a02_orders`), Project 05 (`store_sales`, `sales_data`) |
| **Stage 3: Relational Joins, Subqueries & Analytical SQL** | Modules 11–16 | Joins (`INNER`, `LEFT`, `RIGHT`, `CROSS`, `SELF`), Subqueries (`EXISTS`, correlated), Set Operations (`UNION`, `UNION ALL`), CTEs (`WITH`, Recursive CTEs), Window Functions (`ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG`, `LEAD`), String/Numeric/Date Functions | Project 02 (`a02_*`), Project 03 (`a03_*`, `a06_*`), Project 04 (`a04_*`), Project 07 (`myntra_*`) |
| **Stage 4: Data Engineering, Optimization & Database Administration** | Modules 17–22 | Data Cleaning with SQL, Normalization (1NF–3NF) & ER Design, Indexes & `EXPLAIN` Optimization, Transactions (`ACID`, Isolation Levels) & Security, Stored Procedures/Functions/Triggers, Views/JSON/Generated Columns | Project 06 (`zero_*` data cleaning & churn), Project 07 (e-commerce payment reconciliation) |

## 2. Module-by-Module Study Guide

1. **[Module 01: Database Fundamentals](../learning/01-database-fundamentals/README.md)** — Data vs. information, DBMS vs. RDBMS, SQL vs. MySQL, tables/rows/columns, keys, client-server architecture.
2. **[Module 02: MySQL Installation and Workbench](../learning/02-mysql-workbench/README.md)** — Windows installation, local connections, SQL Editor, importing `.sql` dumps and `.csv` files (including semicolon-delimited files), exporting schemas, troubleshooting errors.
3. **[Module 03: SQL Data Types](../learning/03-data-types/README.md)** — Numeric (`INT`, `BIGINT`, `DECIMAL` vs `FLOAT`/`DOUBLE`), String (`CHAR` vs `VARCHAR`, `TEXT`, `ENUM`), Temporal (`DATE`, `DATETIME` vs `TIMESTAMP`), `BOOLEAN`/`TINYINT(1)`, and `NULL`.
4. **[Module 04: Database and Table Creation](../learning/04-database-and-tables/README.md)** — `CREATE/DROP DATABASE`, `CREATE/ALTER/RENAME/TRUNCATE/DROP TABLE`, `DESCRIBE`, `SHOW CREATE TABLE`, and safe disposable database practices.
5. **[Module 05: SQL Command Categories](../learning/05-sql-command-categories/README.md)** — Clear distinction and syntax for `DDL`, `DML`, `DQL`, `DCL`, and `TCL`.
6. **[Module 06: Constraints and Keys](../learning/06-constraints-and-keys/README.md)** — `PRIMARY KEY`, `FOREIGN KEY` (`ON DELETE CASCADE`, `ON DELETE SET NULL`), `UNIQUE`, `NOT NULL`, `DEFAULT`, `CHECK` (`a01_sales`), `AUTO_INCREMENT` (`a06_*`), composite and candidate keys.
7. **[Module 07: Data Manipulation (DML)](../learning/07-data-manipulation/README.md)** — Single and multi-row `INSERT`, safe `UPDATE` and `DELETE`, `REPLACE`, `SQL_SAFE_UPDATES`, and `DELETE` vs `TRUNCATE` vs `DROP`.
8. **[Module 08: SELECT and Filtering](../learning/08-select-and-filtering/README.md)** — Logical query execution order, `DISTINCT`, `WHERE`, `AND`/`OR`/`NOT`, `IN`, `BETWEEN`, `LIKE`, `IS NULL`, `ORDER BY`, `LIMIT`/`OFFSET`, aliases.
9. **[Module 09: Aggregate Functions](../learning/09-aggregate-functions/README.md)** — `COUNT(*)` vs `COUNT(col)`, `SUM`, `AVG`, `MIN`, `MAX`, `GROUP BY`, `HAVING` vs `WHERE`.
10. **[Module 10: Conditional Logic](../learning/10-conditional-logic/README.md)** — Searched and simple `CASE`, `IF()`, `IFNULL()`, `COALESCE()`, `NULLIF()`, pivoting with `SUM(CASE WHEN ...)`.
11. **[Module 11: SQL Joins](../learning/11-joins/README.md)** — `INNER JOIN`, `LEFT JOIN`, `RIGHT JOIN`, `CROSS JOIN`, `SELF JOIN` (`a03_emp`, `a04_employee`, `a02_customers`), multi-table joins, orphan detection, avoiding fan-out duplicates.
12. **[Module 12: Subqueries](../learning/12-subqueries/README.md)** — Scalar, multi-row (`IN`, `ANY`, `ALL`), nested, and correlated subqueries, `EXISTS` vs `IN`, and the `NOT IN` + `NULL` trap (`a03_orders`).
13. **[Module 13: Set Operations](../learning/13-set-operations/README.md)** — `UNION` vs `UNION ALL` (demonstrated on `myntra_orj`, `myntra_orf`, `myntra_orm` -> `myntra_order_init`).
14. **[Module 14: Common Table Expressions (CTEs)](../learning/14-ctes/README.md)** — `WITH`, chained multi-step CTEs, and `WITH RECURSIVE` hierarchy traversal and date-series generation.
15. **[Module 15: Window Functions](../learning/15-window-functions/README.md)** — `OVER(PARTITION BY ... ORDER BY ...)`, `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG`, `LEAD`, `FIRST_VALUE`, `LAST_VALUE`, frame clauses, running totals, moving averages.
16. **[Module 16: String, Numeric and Date Functions](../learning/16-sql-functions/README.md)** — `CONCAT`, `CONCAT_WS`, `LENGTH` vs `CHAR_LENGTH`, `TRIM`, `REPLACE`, `SUBSTRING`, `ROUND`, `CEIL`, `FLOOR`, `MOD`, `DATEDIFF`, `TIMESTAMPDIFF`, `DATE_FORMAT`, `STR_TO_DATE`.
17. **[Module 17: Data Cleaning with SQL](../learning/17-data-cleaning/README.md)** — Deduplication (`zero_employee_records`, `a06_users`), domain typo and phone repair (`zero_employees_record`), whitespace/address cleaning (`zero_cleandata`), string-to-`DATETIME` conversion (`myntra_order_init` -> `myntra_order_master`).
18. **[Module 18: Database Relationships and Normalization](../learning/18-database-design/README.md)** — 1:1, 1:N, M:N cardinality, junction tables (`order_items`), 1NF, 2NF, 3NF, controlled denormalization (`order_master`), Mermaid ER diagrams.
19. **[Module 19: Indexes and Query Optimization](../learning/19-indexes-and-optimization/README.md)** — B-Tree clustered and secondary indexes in InnoDB, composite indexes (leftmost prefix rule), `EXPLAIN`, sargable predicates, covering indexes.
20. **[Module 20: Transactions and Database Security](../learning/20-transactions-and-security/README.md)** — `START TRANSACTION`, `COMMIT`, `ROLLBACK`, `SAVEPOINT`, ACID, isolation levels, `CREATE USER`, `GRANT`, `REVOKE`, least privilege, SQL injection prevention.
21. **[Module 21: Stored Programs and Triggers](../learning/21-stored-programs/README.md)** — Stored procedures (`IN`/`OUT`), deterministic functions, `IF`/`CASE`/loops/cursors, `BEFORE`/`AFTER` triggers, scheduled events (clearly labeled supplementary material).
22. **[Module 22: Advanced MySQL Concepts](../learning/22-advanced-mysql/README.md)** — Views, temporary tables, JSON functions (`JSON_EXTRACT`, `JSON_TABLE`), `GENERATED ALWAYS AS` columns, backup strategies (`mysqldump`), query profiling.
