# Level 3: Advanced SQL Interview Questions & Answers

## 1. Common Table Expressions (`WITH` CTEs)
CTEs define modular, named temporary result sets at the start of a query, replacing unreadable nested subqueries and allowing the same intermediate aggregation to be referenced multiple times.

## 2. Recursive CTEs (`WITH RECURSIVE`)
Composed of an **anchor member** (e.g., top-level managers `WHERE manager_id IS NULL` in `a04_employee` or `a03_emp`), combined via `UNION ALL` with a **recursive member** that joins back to the CTE (`INNER JOIN cte_org ON e.manager_id = cte_org.emp_id`) until no deeper child rows exist.

## 3. Window Functions (`OVER`, `PARTITION BY`, `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG`, `LEAD`)
Compute rankings, running totals, moving averages, and period-over-period comparisons without collapsing individual rows.
- **`ROW_NUMBER()`**: Unique sequential numbers (`1, 2, 3, 4`), breaking ties arbitrarily unless a tie-breaker column is in `ORDER BY`.
- **`RANK()`**: Gives tied rows the same rank and skips subsequent ranks (`1, 1, 3, 4`).
- **`DENSE_RANK()`**: Gives tied rows the same rank without skipping (`1, 1, 2, 3` — verified on `a06_employees` Department 10 where Ravi and Priya tie at `65000.00` and Akshay is rank `2` at `50000.00`).

## 4. How MySQL InnoDB Indexes Work (Clustered vs. Secondary Indexes)
- **Clustered Index (`PRIMARY KEY`)**: InnoDB stores table rows physically inside the primary key B+Tree leaf pages.
- **Secondary Index**: Leaf nodes store the indexed column(s) plus the primary key value.
- **Composite Index Leftmost Prefix Rule**: An index on `(colA, colB, colC)` serves queries filtering on `(colA)`, `(colA, colB)`, or `(colA, colB, colC)`, but cannot serve a filter on `colB` alone.

## 5. Query Optimization & Sargability
- Avoid `SELECT *` on wide tables (`myntra_order_master` has 43 columns; `PG Forward Settled.csv` has 165 columns).
- Use **sargable** predicates (`created_on >= '2026-03-01' AND created_on < '2026-04-01'` instead of `MONTH(created_on) = 3`) so MySQL can perform an index range scan instead of evaluating the function on every row.
- Pre-aggregate `1:N` child tables before joining to avoid fan-out and redundant sorting.

## 6. Reading `EXPLAIN` and `EXPLAIN ANALYZE`
- Check **`type`** (`const` / `eq_ref` / `ref` / `range` are good; `ALL` indicates a Full Table Scan).
- Check **`key`** (actual index used) vs **`possible_keys`**.
- Check **`rows`** (estimated rows scanned) and **`Extra`** (`Using index` = fast covering index; `Using filesort` / `Using temporary` = potential optimization target).

## 7. Transactions (`START TRANSACTION`, `COMMIT`, `ROLLBACK`, `SAVEPOINT`)
Group multi-statement operations (such as debiting `a04_accounts` and inserting a ledger entry in `a04_transactions`) so partial failures never corrupt account balances.

## 8. ACID Properties
- **Atomicity** (all-or-nothing via Undo Logs), **Consistency** (all constraints satisfied), **Isolation** (MVCC snapshots and row locks), **Durability** (Redo Logs flushed to disk on commit).

## 9. Transaction Isolation Levels
- `READ UNCOMMITTED`, `READ COMMITTED`, **`REPEATABLE READ` (MySQL InnoDB default — uses MVCC + Next-Key Locking to prevent dirty, non-repeatable, and phantom reads)**, and `SERIALIZABLE`.

## 10. Stored Procedures vs. Functions
Stored procedures (`CALL sp_name(...)`) support transaction control (`COMMIT`/`ROLLBACK`), multiple result sets, and `OUT` parameters; stored functions must return a single scalar value and can be invoked directly inside `SELECT` expressions.

## 11. Triggers (`BEFORE` / `AFTER` `INSERT` / `UPDATE` / `DELETE`)
Event-driven procedural blocks attached to a table that automatically validate input (`BEFORE INSERT`) or write immutable audit trails (`AFTER UPDATE` referencing `OLD.balance` and `NEW.balance`).
