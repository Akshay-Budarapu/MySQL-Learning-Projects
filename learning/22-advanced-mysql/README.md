# Module 22: Advanced MySQL Concepts

> **Transparency Note**: The concepts in this module (Views, Temporary Tables, Generated Columns, and JSON Functions) are **supplementary advanced MySQL 8.0 examples** applied to the archive's schemas to complete the interview and portfolio curriculum.

## 1. Views (`CREATE OR REPLACE VIEW`)
A **View** is a saved virtual table defined by a `SELECT` query.
- **Benefits**:
  1. **Encapsulates Complex Joins**: Save the 4-table e-commerce invoice query or the Myntra monthly KPI rollup as `vw_monthly_order_kpis`.
  2. **Column-Level Security**: Expose a view `vw_public_customers` that masks or omits `phone` and `email` while revoking direct `SELECT` access on the underlying `customers` table.

## 2. Temporary Tables (`CREATE TEMPORARY TABLE`)
A **Temporary Table** is visible only to the current client session and is automatically dropped when the session disconnects. Useful for multi-step ETL staging (such as loading and deduplicating monthly Myntra settlement CSVs before merging into production tables).

## 3. Generated (Computed) Columns (`GENERATED ALWAYS AS`)
MySQL 8.0 supports columns whose values are automatically computed from an expression:
- **`VIRTUAL` Generated Column**: Evaluated on the fly during reads (takes 0 disk space, and **can still be indexed**!).
- **`STORED` Generated Column**: Computed and written to disk on every `INSERT`/`UPDATE`.
- *Practical Application on `myntra.order_master`*: In `myntra_order_master.sql`, `discount_percentage` and `profit` were manually maintained columns. Defining `net_margin DECIMAL(10,2) GENERATED ALWAYS AS (final_amount - seller_price - gt_charges) VIRTUAL` guarantees the calculation never drifts out of sync!

## 4. Native JSON Functions in MySQL 8.0
MySQL 8.0 includes a binary `JSON` data type and functions:
- `JSON_OBJECT('key', val, ...)` and `JSON_ARRAY(...)` to build JSON payloads from relational rows.
- `JSON_EXTRACT(doc, '$.path')` (or `doc->>'$.path'`) to query fields inside a JSON column.

## 5. Backup Strategies & Query Profiling
- **Logical Backups (`mysqldump`)**: Used to create all 69 `.sql` files in this archive (`mysqldump -u root -p --single-transaction --routines --triggers db_name > backup.sql`). `--single-transaction` takes a non-blocking consistent MVCC snapshot on InnoDB tables.
- **Query Profiling (`EXPLAIN ANALYZE`)**: In MySQL 8.0.18+, `EXPLAIN ANALYZE SELECT ...` executes the query and prints actual elapsed milliseconds and actual row counts at every iterator step.
