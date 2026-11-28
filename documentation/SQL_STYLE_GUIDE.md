# MySQL 8.0 & SQL Engineering Style Guide (`SQL_STYLE_GUIDE.md`)

## 1. Naming Conventions
- **Keywords**: Uppercase for all SQL reserved keywords (`SELECT`, `FROM`, `INNER JOIN`, `WHERE`, `GROUP BY`, `HAVING`, `ORDER BY`, `LIMIT`, `WITH`, `OVER`, `PARTITION BY`).
- **Identifiers (Schemas, Tables, Columns, Views, Procedures)**: `lowercase_snake_case` (e.g., `order_master`, `order_line_id`, `vw_monthly_kpis`, `sp_transfer_funds`).
- **Backticks**: Required only when querying legacy/raw dump columns containing spaces (e.g., `` `order line id` `` in `myntra_order_init`). New schemas must never use spaces in identifiers.
- **Constraint Naming**:
  - Primary Key: `PRIMARY KEY (col)`
  - Foreign Key: `fk_<child_table>_<parent_table>` (e.g., `fk_orders_customers`)
  - Unique Key: `uq_<table_name>_<column_name>` (e.g., `uq_customers_email`)
  - Check Constraint: `chk_<table_name>_<column_rule>` (e.g., `chk_accounts_balance_nonneg`)
  - Secondary Index: `idx_<table_name>_<column_list>` (e.g., `idx_order_master_month_status`)

## 2. Query Formatting & Readability
- **No `SELECT *` in Production or Analytical Queries**: Always list columns explicitly and provide descriptive aliases using `AS`.
- **Explicit Join Syntax**: Always write `INNER JOIN`, `LEFT JOIN`, `RIGHT JOIN`, or `CROSS JOIN` with an explicit `ON` clause. Comma joins (`FROM a, b WHERE a.id = b.id`) are forbidden.
- **Table Aliases**: Use concise, meaningful aliases (`o` for `orders`, `oi` for `order_items`, `c` for `customers`, `dp` for `delivery_partners`) and qualify every column in multi-table queries.
- **CTEs Over Nested Subqueries**: Use `WITH cte_name AS (...)` instead of deeply nested derived tables.

## 3. Data Type & Null-Safety Rules
- **Currency & Financial Amounts**: Always use `DECIMAL(12, 2)` or `DECIMAL(10, 2)` — never `FLOAT` or `DOUBLE`.
- **Null-Safe Arithmetic**: Wrap nullable numeric columns (`discount`, `Overtime_Pay`, `total_amount`) in `COALESCE(col, 0)` before arithmetic operations (`+`, `-`), and wrap divisors in `NULLIF(divisor, 0)` to prevent division by zero.
- **Anti-Joins**: Always use `NOT EXISTS` or `LEFT JOIN ... WHERE right_pk IS NULL` instead of `NOT IN (SELECT ...)` when the subquery column is nullable.
- **Sargable Date Filtering**: Filter indexed `DATE`/`DATETIME` columns using range comparisons (`created_on >= '2026-03-01' AND created_on < '2026-04-01'`) rather than wrapping the column in `YEAR()` or `MONTH()`.
