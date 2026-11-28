# Level 1: Beginner SQL Interview Questions & Answers

> **Provenance Note**: Newly authored interview preparation material using actual tables from the archive (`a01`–`a06`, `zero`, `myntra`) to illustrate every answer.

## 1. What is SQL?
**SQL (Structured Query Language)** is the standard declarative language (ANSI/ISO SQL) used to define, manipulate, control, and query data in relational databases. You specify *what* result set you want (`SELECT emp_name FROM a01_employee WHERE salary > 40000;`), and the database optimizer determines *how* to fetch it.

## 2. What is MySQL?
**MySQL** is an open-source **Relational Database Management System (RDBMS)** originally created by MySQL AB and maintained by Oracle. It runs as a server daemon (`mysqld`), manages physical storage through pluggable engines (**InnoDB** by default in MySQL 8.0), and executes SQL queries.

## 3. Difference between SQL and MySQL

| Feature | SQL | MySQL |
| :--- | :--- | :--- |
| **Definition** | A query and database programming language | A relational database management system (software) |
| **Function** | Used to write commands (`SELECT`, `INSERT`, `CREATE TABLE`) | Stores data on disk, manages transactions, and executes SQL |
| **Portability** | Shared across MySQL, PostgreSQL, SQL Server, Oracle, SQLite | Implements standard SQL plus MySQL extensions (`AUTO_INCREMENT`, `ENUM`) |

## 4. What is a Primary Key?
A **Primary Key (`PRIMARY KEY`)** is a column (or set of columns) that uniquely identifies every row in a table.
- **Rules**: Must be **`UNIQUE`** and **`NOT NULL`**, and a table can have **at most one** primary key.
- **InnoDB Storage**: In MySQL InnoDB, the primary key is the **clustered index** (table rows are physically stored in primary-key sorted order).
- **Archive Example**: `PRIMARY KEY (customer_id)` in `a02_customers.sql`.

## 5. What is a Foreign Key?
A **Foreign Key (`FOREIGN KEY`)** is a column (or set of columns) in a child table that references the `PRIMARY KEY` (or `UNIQUE` key) of a parent table to enforce **referential integrity**.
- **Archive Example**: In `a05_orders.sql`:
  ```sql
  CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`)
  ON DELETE CASCADE ON UPDATE CASCADE
  ```
  This prevents inserting an order for a non-existent `customer_id`.

## 6. What is `NULL`?
`NULL` represents a **missing, unknown, or inapplicable value**.
- `NULL` is **not** equal to `0` (numeric zero) or `''` (empty string).
- Comparing `col = NULL` or `col != NULL` always returns `UNKNOWN` (never `TRUE`). You must test for `NULL` using **`IS NULL`** or **`IS NOT NULL`**, and handle fallback values with **`COALESCE(col, fallback)`** or **`IFNULL(col, fallback)`**.

## 7. `WHERE` versus `HAVING`

| Aspect | `WHERE` | `HAVING` |
| :--- | :--- | :--- |
| **Target** | Filters individual **rows** | Filters aggregated **groups** |
| **Execution Order** | Runs **before** `GROUP BY` | Runs **after** `GROUP BY` |
| **Aggregate Functions?** | Cannot contain `COUNT()`, `SUM()`, `AVG()` | Designed specifically for `HAVING COUNT(*) > 5`, `HAVING AVG(salary) > 50000` |

```sql
-- Example on a01_es: WHERE filters raw rows; HAVING filters grouped departments
SELECT Department, COUNT(*) AS headcount, ROUND(AVG(Base_Salary), 2) AS avg_sal
FROM a01_es
WHERE Base_Salary > 0
GROUP BY Department
HAVING COUNT(*) >= 100 AND AVG(Base_Salary) > 85000;
```

## 8. `DELETE` versus `TRUNCATE` versus `DROP`

| Dimension | `DELETE` | `TRUNCATE` | `DROP` |
| :--- | :--- | :--- | :--- |
| **Category** | DML | DDL | DDL |
| **Scope** | Removes specific rows matching `WHERE` (or all rows if no `WHERE`) | Removes **all** rows by deallocating data pages | Removes the entire table definition, indexes, and data |
| **Rollback (`ROLLBACK`)?** | **Yes** (inside an uncommitted transaction) | **No** (auto-commits in MySQL) | **No** (auto-commits in MySQL) |
| **Resets `AUTO_INCREMENT`?** | No | Yes | Table is deleted |
| **Fires `DELETE` Triggers?** | Yes | No | No |

## 9. `CHAR` versus `VARCHAR`
- **`CHAR(n)`**: Fixed-length string (`0`–`255` characters), padded with spaces to length `n`. Best for fixed-width codes (`CHAR(2)` country code `'IN'`, `'US'`).
- **`VARCHAR(n)`**: Variable-length string, storing only the actual characters plus a 1- or 2-byte length prefix. Best for names, emails, and cities (`name VARCHAR(50)` in `a02_customers.sql`).

## 10. `COUNT(*)` versus `COUNT(column)`
- **`COUNT(*)`** counts **all rows** in the group, regardless of `NULL` values.
- **`COUNT(column)`** counts only rows where **`column IS NOT NULL`**.
- **Verified Example on `a02_orders` (20 rows)**:
  - `COUNT(*)` = **`20`**
  - `COUNT(total_amount)` = **`13`** (because 7 orders have `total_amount IS NULL`)
  - `COUNT(delivery_partner_id)` = **`14`** (because 6 orders have `delivery_partner_id IS NULL`)
