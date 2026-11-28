# Level 2: Intermediate SQL Interview Questions & Answers

## 1. Different SQL Joins (`INNER`, `LEFT`, `RIGHT`, `CROSS`, `SELF`)
- **`INNER JOIN`**: Returns rows with matching keys in both tables.
- **`LEFT JOIN`**: Returns all rows from the left table and matched rows from the right table (`NULL` when no match exists).
- **`RIGHT JOIN`**: Returns all rows from the right table and matched rows from the left table (`NULL` when no match exists).
- **`CROSS JOIN`**: Cartesian product ($M \times N$ rows) without a join condition.
- **`SELF JOIN`**: Joins a table to itself using two aliases (e.g., `a03_emp e LEFT JOIN a03_emp m ON e.ManagerID = m.EmpID` to pair employees with their managers, or `a02_customers` for customer referral chains).

## 2. How `GROUP BY` Works & `ONLY_FULL_GROUP_BY` in MySQL 8.0
`GROUP BY` collapses rows sharing identical values in the grouping columns into a single summary row per group. In MySQL 8.0, `ONLY_FULL_GROUP_BY` is enabled by default, requiring that every non-aggregated column in the `SELECT` list must either appear in the `GROUP BY` clause or be functionally dependent on a primary/unique key in `GROUP BY`.

## 3. Aggregate Functions & `NULL` Behavior
`SUM()`, `AVG()`, `MIN()`, `MAX()`, and `COUNT(col)` ignore `NULL` inputs. Critically, `AVG(discount)` divides `SUM(discount)` by `COUNT(discount)` (non-null count). When `NULL` represents zero discount (as in `a01_store_sales`), use `AVG(COALESCE(discount, 0))` so zero-discount orders are included in the denominator.

## 4. Subqueries (Scalar, Multi-Row, Correlated, `EXISTS`)
- **Non-correlated subquery**: Executes once independently (`WHERE salary > (SELECT AVG(salary) FROM a03_employees)`).
- **Correlated subquery**: References outer-query columns (`WHERE e1.salary > (SELECT AVG(e2.salary) FROM a06_employees e2 WHERE e2.dept_id = e1.dept_id)`).
- **`EXISTS` vs `IN`**: `EXISTS` short-circuits on the first matching row, whereas **`NOT IN` returns 0 rows if the subquery result contains even a single `NULL` value** (such as `a03_orders.customer_id` on orders `105` and `107`). Always use `NOT EXISTS` or `LEFT JOIN ... WHERE key IS NULL` for anti-joins.

## 5. `UNION` versus `UNION ALL`
- **`UNION ALL`** concatenates rows vertically without deduplicating or sorting (fast; used to combine `myntra_orj` + `myntra_orf` + `myntra_orm` into `myntra_order_init`'s 4,966 rows).
- **`UNION`** removes duplicate rows across the combined output, incurring a temporary table sort/hash overhead.

## 6. `CASE` Expressions & Conditional Pivoting
`CASE WHEN cond THEN val ELSE fallback END` enables inline bucketing (such as salary tiers `'High Salary'`, `'Medium Salary'`, `'Low Salary'` in `a03_employees`) and row-to-column pivoting via `SUM(CASE WHEN payment_status = 'Success' THEN amount ELSE 0 END)` on `a04_transactions`.

## 7. Database Constraints (`PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, `DEFAULT`, `CHECK`)
Enforce structural integrity at the engine level so buggy application queries cannot insert negative sale amounts (`CHECK (amount > 0)` in `a01_sales.sql`), duplicate student names (`UNIQUE KEY name` in `a01_students.sql`), or orphan order items (`FOREIGN KEY ... ON DELETE CASCADE` in `a05_order_items.sql`).

## 8. Database Normalization (1NF, 2NF, 3NF)
- **1NF**: Atomic column values, no repeating column groups.
- **2NF**: 1NF + no partial dependency on a composite primary key.
- **3NF**: 2NF + no transitive dependency between non-key columns (e.g., separating `Department -> Department_Name` out of `a01_es`'s 10,291 rows into a dedicated `departments` lookup table).

## 9. Identifying & Removing Duplicate Records
- **Identify**: `SELECT emp_name, department, city, salary, joining_date, COUNT(*) FROM zero_employee_records GROUP BY emp_name, department, city, salary, joining_date HAVING COUNT(*) > 1;`
- **Safely Remove**: Partition by the business key using `ROW_NUMBER() OVER (PARTITION BY ... ORDER BY emp_id)` and keep `row_num = 1` in a cleaned table (reducing `zero_employee_records` from 20 rows to 7 distinct employees).

## 10. `NULL` Handling Functions (`COALESCE`, `IFNULL`, `NULLIF`)
- `COALESCE(a, b, 0)`: Standard ANSI SQL; returns first non-null argument.
- `IFNULL(a, 0)`: MySQL 2-argument equivalent.
- `NULLIF(a, b)`: Returns `NULL` when `a = b` (prevents divide-by-zero via `/ NULLIF(denominator, 0)` and converts blank CSV strings `NULLIF(TRIM(col), '')` to `NULL`).
