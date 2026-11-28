# Module 21: Stored Programs and Triggers *(Supplementary Material)*

> **Transparency Note**: The original archive contains `sys_routines.sql` (an empty routine dump from MySQL's internal `sys` schema) and **zero user-authored stored procedures, functions, triggers, or events**. All examples in this module are **newly developed supplementary material** designed using the actual project schemas (`a04` Banking and `a02` Restaurant Orders) for interview readiness.

## 1. Stored Procedures vs. User-Defined Functions (UDFs)

| Feature | Stored Procedure (`CREATE PROCEDURE`) | Stored Function (`CREATE FUNCTION`) |
| :--- | :--- | :--- |
| **Invocation** | `CALL proc_name(arg1, @out_val);` | Inside SQL expressions: `SELECT fn_net_amount(price, qty, discount) FROM ...;` |
| **Return Value** | Returns 0, 1, or multiple result sets and/or `OUT`/`INOUT` parameters | **Must** return a single scalar value (`RETURNS DECIMAL(10,2)`) |
| **Transaction Control?** | Can execute `START TRANSACTION`, `COMMIT`, `ROLLBACK` | Cannot commit or roll back transactions |
| **DML Allowed?** | Yes (`INSERT`, `UPDATE`, `DELETE`) | Typically read-only / deterministic computation (`DETERMINISTIC NO SQL`) |

## 2. Control Flow, Cursors, Triggers & Scheduled Events
- **Variables & Control Flow**: `DECLARE var_name TYPE DEFAULT val;`, `SET`, `SELECT ... INTO`, `IF ... THEN ... ELSEIF ... ELSE ... END IF;`, `CASE`, and `WHILE` / `LOOP` with `LEAVE`.
- **Cursors**: Row-by-row iterator used inside a stored procedure when set-based SQL cannot express sequential external calls (always prefer set-based `UPDATE`/`SELECT` over cursors for performance!).
- **Triggers (`BEFORE`/`AFTER` `INSERT`/`UPDATE`/`DELETE`)**: Automatically executes in response to DML on a table, accessing `NEW.col` and `OLD.col` (e.g., an `AFTER INSERT` trigger on `a04_transactions` that automatically deducts `NEW.amount` from `a04_accounts.balance` when `NEW.payment_status = 'Success'`, and logs an audit row).
- **Scheduled Events (`CREATE EVENT`)**: MySQL's built-in cron scheduler (`ON SCHEDULE EVERY 1 DAY`) for automated nightly summaries or stale-cart cleanup.
