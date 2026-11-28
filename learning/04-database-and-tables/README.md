# Module 04: Database and Table Creation (DDL Operations)

## 1. Database-Level Commands
- **`CREATE DATABASE [IF NOT EXISTS] db_name;`**: Creates a new database schema.
- **`SHOW DATABASES;`**: Lists all databases visible to the current user.
- **`USE db_name;`**: Sets the active default database for the current session.
- **`DROP DATABASE [IF EXISTS] db_name;`**: Permanently deletes the database and **every table and row inside it**.

## 2. Table Creation & Inspection Commands
- **`CREATE TABLE table_name (...);`**: Defines a new table's columns, data types, keys, and engine.
- **`SHOW TABLES;`**: Lists all tables inside the currently active database.
- **`DESCRIBE table_name;`** (or `DESC table_name;`): Displays column names, data types, nullability, key status (`PRI`, `UNI`, `MUL`), default values, and `auto_increment`.
- **`SHOW CREATE TABLE table_name;`**: Returns the exact full `CREATE TABLE` DDL statement (including constraint names, indexes, engine, and collation).

## 3. Modifying & Removing Tables (`ALTER`, `RENAME`, `TRUNCATE`, `DROP`)
- **`ALTER TABLE`**: Adds, modifies, renames, or drops columns and constraints without recreating the table:
  - `ALTER TABLE employee ADD COLUMN pk_Ready INT;`
  - `ALTER TABLE employee MODIFY COLUMN salary DECIMAL(10,2) NOT NULL;`
  - `ALTER TABLE employee ADD PRIMARY KEY (emp_id);` (Crucial fix for `a01_employee.sql`, `a03_employees.sql`, and `a06_employees.sql`, which lacked primary keys in the original dumps!)
- **`RENAME TABLE old_name TO new_name;`**: Atomically renames a table (e.g., renaming the cryptic `a01.the` or `a03.c` and `a03.o` to descriptive names).

## 4. Comparing Destructive Operations: `DELETE` vs. `TRUNCATE` vs. `DROP`

| Feature | `DELETE FROM table` | `TRUNCATE TABLE table` | `DROP TABLE table` |
| :--- | :--- | :--- | :--- |
| **SQL Category** | DML | DDL | DDL |
| **What it Removes** | Selected rows (or all rows if no `WHERE`) | All rows (recreates empty table storage) | Entire table structure, indexes, privileges, and all rows |
| **Supports `WHERE` Filter?** | **Yes** | **No** | **No** |
| **Transaction Rollback (`ROLLBACK`)?** | **Yes** (if inside uncommitted transaction) | **No** (implicitly commits in MySQL) | **No** (implicitly commits in MySQL) |
| **Resets `AUTO_INCREMENT` Counter?** | **No** | **Yes** (resets to 1) | Table no longer exists |
| **Fires `ON DELETE` Triggers?** | **Yes** | **No** | **No** |

> **Safety Rule**: Always demonstrate `TRUNCATE` and `DROP` inside a disposable practice database (`mod04_sandbox_db`), never against your primary project databases.
