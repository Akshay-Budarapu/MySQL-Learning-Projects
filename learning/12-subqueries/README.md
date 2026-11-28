# Module 12: Subqueries (Scalar, Multi-Row, Correlated, `EXISTS`)

## 1. Types of Subqueries
1. **Single-Row (Scalar) Subquery**: Returns exactly 1 row and 1 column; used with `=`, `>`, `<`, `>=`, `<=` (e.g., employees earning above the company-wide average salary).
2. **Multiple-Row Subquery**: Returns 1 column with multiple rows; used with `IN`, `NOT IN`, `ANY`, `ALL`.
3. **Correlated Subquery**: References a column from the outer query (`WHERE e1.salary > (SELECT AVG(e2.salary) FROM a06_employees e2 WHERE e2.dept_id = e1.dept_id)`).
4. **`EXISTS` / `NOT EXISTS` Subquery**: Tests whether the correlated inner query returns at least one row. Stops scanning the inner table on the **very first match** (short-circuit evaluation).

## 2. Critical Pitfall: The `NOT IN` + `NULL` Trap (Demonstrated on `a03_orders`!)
- Look at `a03_orders.sql`: rows `105` and `107` have **`customer_id IS NULL`**.
- If you run:
  ```sql
  -- BUGGY QUERY: Returns 0 rows!
  SELECT * FROM a03_customers
  WHERE customer_id NOT IN (SELECT customer_id FROM a03_orders);
  ```
  **It returns 0 rows!** Why? Because `x NOT IN (1, 2, 3, 4, 6, NULL)` expands to `x != 1 AND x != 2 ... AND x != NULL`. In SQL three-valued logic, `x != NULL` is `UNKNOWN`, and `TRUE AND UNKNOWN` is `UNKNOWN` (falsy in `WHERE`)!
- **The Fix**: Always prefer **`NOT EXISTS`** (or add `WHERE customer_id IS NOT NULL` inside `NOT IN`).

## 3. When to Choose a `JOIN` vs. a Subquery
- Prefer a **`JOIN`** when you need columns from both tables in the final `SELECT` list.
- Prefer **`EXISTS` / `NOT EXISTS`** when checking whether related records exist in a `1:N` child table (`orders`, `transactions`) without risking row duplication (fan-out) from the child table.
