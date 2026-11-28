# Module 07: Data Manipulation (`INSERT`, `UPDATE`, `DELETE`, `REPLACE`)

## 1. Inserting Data (`INSERT`)
- **Single-Row Explicit Column Insert (Best Practice)**: Always specify column names explicitly so schema alterations do not break scripts:
  ```sql
  INSERT INTO customers (ID, NAME, AGE, ADDRESS, SALARY)
  VALUES (1, 'Ramesh', 32, 'Ahmedabad', 20000.00);
  ```
- **Multi-Row Batch Insert (Used Across All 69 Archive Dumps)**: Inserts multiple tuples in a single network round-trip and B-Tree index flush:
  ```sql
  INSERT INTO employee (emp_id, emp_name, age, salary, department) VALUES
  (101, 'Amit', 25, 30000, 'HR'),
  (102, 'Neha', 28, 45000, 'Finance'),
  (103, 'Rahul', 35, 60000, 'IT');
  ```

## 2. Updating & Deleting Rows Safely (`UPDATE`, `DELETE`)
- **Golden Rule of `UPDATE` and `DELETE`**: **Run a `SELECT` with the exact same `WHERE` clause first** to verify which rows will be affected, and wrap multi-row modifications in `START TRANSACTION; ... COMMIT;`.
- **`INSERT ... ON DUPLICATE KEY UPDATE` vs. `REPLACE INTO`**:
  - `REPLACE INTO` is a MySQL extension that **deletes** the conflicting row and **re-inserts** a new row if a `PRIMARY KEY` or `UNIQUE` key collision occurs. **Warning**: Because `REPLACE` performs a `DELETE` behind the scenes, it can trigger `ON DELETE CASCADE` on child tables and reset omitted columns to default values!
  - Prefer `INSERT INTO ... ON DUPLICATE KEY UPDATE` whenever you want an idempotent upsert that preserves foreign key children.

## 3. Summary Comparison: `DELETE` vs. `TRUNCATE` vs. `DROP`
- Use **`DELETE FROM table WHERE ...`** (DML) to remove specific rows while preserving transaction rollback and firing triggers.
- Use **`TRUNCATE TABLE table`** (DDL) only when intentionally wiping an entire staging table and resetting `AUTO_INCREMENT`.
- Use **`DROP TABLE table`** (DDL) only when permanently removing the table definition itself.
