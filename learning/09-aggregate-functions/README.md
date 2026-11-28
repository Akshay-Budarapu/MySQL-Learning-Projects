# Module 09: Aggregate Functions (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`, `GROUP BY`, `HAVING`)

## 1. Core Aggregate Functions & How They Handle `NULL`
- **`COUNT(*)`**: Counts **every row** in the group, including rows with `NULL` columns.
- **`COUNT(column)`**: Counts only rows where `column IS NOT NULL`.
  - *Verified Example (`a02_orders`)*: `COUNT(*) = 20`, whereas `COUNT(total_amount) = 13` (because 7 orders have `total_amount IS NULL`) and `COUNT(delivery_partner_id) = 14` (because 6 orders have `delivery_partner_id IS NULL`).
- **`COUNT(DISTINCT column)`**: Counts unique non-null values in a column.
- **`SUM(column)`**: Totals all non-null numeric values (returns `NULL` if all values are `NULL`; wrap in `COALESCE(SUM(col), 0)`).
- **`AVG(column)`**: Divides `SUM(column)` by `COUNT(column)` — meaning **`NULL` rows are ignored in the denominator**, not treated as `0`! If `NULL` represents zero (such as `discount IS NULL` in `a01_store_sales` or `a02_order_items`), use `AVG(COALESCE(discount, 0))` to compute the true average across all orders.
- **`MIN(column)` / `MAX(column)`**: Returns the lowest and highest non-null value (works on numbers, dates, and strings).

## 2. `WHERE` vs. `HAVING` (Critical Interview Distinction)

| Clause | When It Executes | What It Filters | Can It Use Aggregate Functions (`SUM`, `AVG`, `COUNT`)? |
| :--- | :--- | :--- | :--- |
| **`WHERE`** | **Before** `GROUP BY` | Individual raw table rows | **No** (`WHERE AVG(salary) > 50000` is a syntax error) |
| **`HAVING`** | **After** `GROUP BY` | Aggregated groups | **Yes** (`HAVING AVG(Base_Salary) > 95000 AND COUNT(*) >= 100`) |

> **Best Practice**: Never put non-aggregated row filters inside `HAVING` if they can be placed in `WHERE`. Filtering rows early in `WHERE` reduces the number of rows that MySQL has to sort/hash during `GROUP BY` and allows index usage.
