# Module 15: Window Functions (`OVER`, `PARTITION BY`, Ranking, Value & Frame Functions)

## 1. Why Window Functions Are Essential in MySQL 8.0+
Standard `GROUP BY` collapses rows into one summary row per group. A **Window Function** (`func() OVER (PARTITION BY ... ORDER BY ...)`) computes aggregates, rankings, or row-to-row comparisons across a window of related rows **while keeping every individual row intact**.

## 2. Ranking Functions: `ROW_NUMBER()` vs. `RANK()` vs. `DENSE_RANK()`
Consider `a06_employees.sql` in Department `10` (`IT`), where employees `102` (Ravi) and `103` (Priya) are tied at `salary = 65000.00`, followed by `101` (Akshay) at `50000.00` and `104` (Neha) at `45000.00`:

| Employee | Salary | `ROW_NUMBER()` | `RANK()` | `DENSE_RANK()` | Behavior on Ties |
| :--- | :---: | :---: | :---: | :---: | :--- |
| Ravi (`102`) | `65000.00` | `1` | `1` | `1` | First row |
| Priya (`103`) | `65000.00` | `2` | `1` | `1` | `ROW_NUMBER` assigns distinct sequential numbers; `RANK` and `DENSE_RANK` tie at `1` |
| Akshay (`101`) | `50000.00` | `3` | **`3`** | **`2`** | `RANK` skips rank `2` after a 2-way tie; **`DENSE_RANK` never skips ranks (`2`)** |
| Neha (`104`) | `45000.00` | `4` | `4` | `3` | Continues sequence |

> **Interview Rule**: When asked for the **"N-th highest distinct salary"**, always use **`DENSE_RANK()`** so tied top salaries do not skip the second-highest salary value!

## 3. Offset & Frame Functions (`LAG`, `LEAD`, `FIRST_VALUE`, `LAST_VALUE`, Running Totals)
- **`LAG(col, 1)` / `LEAD(col, 1)`**: Accesses the previous or next row's value within the partition without a self-join (ideal for day-over-day or month-over-month sales growth).
- **`FIRST_VALUE(col)` / `LAST_VALUE(col)`**: Retrieves the first or last value in the window frame. *(Gotcha: `LAST_VALUE()` defaults to `RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`, which returns the current row unless you specify `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING`!)*
- **Running Totals & Moving Averages**:
  - Running Total: `SUM(Sales_Amount) OVER (ORDER BY Sale_Date, Sale_ID ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)`
  - 3-Row Moving Average: `AVG(Sales_Amount) OVER (ORDER BY Sale_Date, Sale_ID ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)`
