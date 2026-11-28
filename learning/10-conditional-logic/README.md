# Module 10: Conditional Logic (`CASE`, `IF`, `IFNULL`, `COALESCE`, `NULLIF`)

## 1. `CASE WHEN ... THEN ... ELSE ... END`
The standard ANSI SQL conditional expression works inside `SELECT`, `ORDER BY`, `GROUP BY`, and aggregate functions (`SUM(CASE WHEN ...)`).
- **Important Evaluation Rule**: MySQL evaluates `WHEN` branches **top-to-bottom** and stops at the **first true condition**. Always order numeric thresholds from most restrictive to least restrictive.
- **Connection to Archive (`a03_employees.sql`)**: Notice that `a03_employees` contains a column `salary_category` with values `'High Salary'`, `'Medium Salary'`, and `'Low Salary'`. With `CASE`, we can dynamically compute or validate that exact tier!

## 2. Null-Handling & Shorthand Functions
- **`COALESCE(val1, val2, ..., fallback)`**: ANSI-standard function returning the **first non-null argument**. Preferred over `IFNULL()` for portability and multi-column fallback chains.
- **`IFNULL(expr, fallback)`**: MySQL 2-argument shorthand equivalent to `COALESCE(expr, fallback)`.
- **`IF(condition, value_if_true, value_if_false)`**: MySQL shorthand for a two-branch `CASE` expression.
- **`NULLIF(expr1, expr2)`**: Returns `NULL` if `expr1 = expr2`, otherwise returns `expr1`.
  - **Two Essential Uses of `NULLIF`**:
    1. **Preventing Division by Zero**: `profit / NULLIF(total_mrp, 0)` safely evaluates to `NULL` instead of throwing a division-by-zero error or warning.
    2. **Cleaning Blank Strings during CSV Import**: `NULLIF(TRIM(packed_on), '')` converts empty strings `''` in `myntra_order_init` into true SQL `NULL`s.
