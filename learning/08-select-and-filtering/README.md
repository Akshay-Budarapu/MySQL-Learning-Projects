# Module 08: `SELECT` and Filtering

## 1. How MySQL Executes a `SELECT` Query (Logical Execution Order)
Beginners write SQL starting with `SELECT`, but the database engine evaluates clauses in this **logical order**:
1. **`FROM` / `JOIN`**: Identifies the source tables (`a03_employees`).
2. **`WHERE`**: Filters individual rows **before** grouping (`salary >= 40000 AND department = 'IT'`).
3. **`GROUP BY`**: Groups surviving rows by shared column values.
4. **`HAVING`**: Filters aggregated groups.
5. **`SELECT`**: Evaluates expressions and assigns column **aliases (`AS`)** (which is why a `SELECT` alias cannot be referenced inside `WHERE`, but *can* be referenced inside `ORDER BY`!).
6. **`DISTINCT`**: Removes duplicate output rows.
7. **`ORDER BY`**: Sorts the final result set (`ASC` or `DESC`).
8. **`LIMIT` / `OFFSET`**: Returns only the requested page of rows.

## 2. Filtering Operators & Predicates (Grounded in Archive Tables)
- **`SELECT DISTINCT`**: Returns unique values (e.g., `SELECT DISTINCT department FROM a03_employees;`).
- **`AND`, `OR`, `NOT`**: Combine Boolean conditions. **Always use parentheses `(...)` when mixing `AND` and `OR`** because `AND` has higher operator precedence than `OR`!
- **`IN (v1, v2, ...)`**: Clean shorthand for multiple `=` conditions (`city IN ('Surat', 'Ahmedabad', 'Mumbai')`).
- **`BETWEEN low AND high`**: Inclusive range check (`salary BETWEEN 40000 AND 75000` is equivalent to `salary >= 40000 AND salary <= 75000`).
- **`LIKE` Pattern Matching**:
  - `%` matches zero or more characters (`email LIKE '%@gmail.com'`).
  - `_` matches exactly one character (`name LIKE 'R____'` for 5-letter names starting with R).
- **`IS NULL` and `IS NOT NULL`**: Essential for checking missing values (such as the 2 missing emails in `a03_employees`, or the 7 `NULL` `total_amount` rows in `a02_orders`).
- **`ORDER BY`, `LIMIT`, and `OFFSET`**: Used for top-N Leaderboards and pagination (`LIMIT 5 OFFSET 0` for page 1, `LIMIT 5 OFFSET 5` for page 2).
