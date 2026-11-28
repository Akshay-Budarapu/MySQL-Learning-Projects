# Module 19: Indexes and Query Optimization (`EXPLAIN` & InnoDB B-Trees)

## 1. What is an Index & How InnoDB Stores Indexes
An **index** is a sorted data structure (most commonly a **B+Tree** in MySQL InnoDB) that allows the query engine to locate rows in $O(\log N)$ time instead of scanning every row in the table ($O(N)$ **Full Table Scan**).
- **Clustered Index (`PRIMARY KEY`) in InnoDB**: Every InnoDB table physically organizes its rows on disk sorted by its `PRIMARY KEY`. The leaf nodes of the clustered index **are the actual data rows**.
  - *Archive Defect*: Tables like `a01_es` (10,291 rows), `zero_customer_records` (9,999 rows), and `myntra_order_master` (4,807 rows) were created **without a `PRIMARY KEY`**! When an InnoDB table lacks a primary key, MySQL silently generates a hidden 6-byte row ID (`GEN_CLUST_INDEX`), losing fast primary-key lookup capability.
- **Secondary Index (`KEY` / `INDEX`)**: Stores the indexed column value(s) plus the row's `PRIMARY KEY` pointer. Looking up non-indexed columns via a secondary index performs a bookmark lookup back to the clustered index (unless all needed columns are inside the index, known as a **Covering Index**).
- **Composite Index & Leftmost Prefix Rule**: An index on `(order_month, order_status, brand)` accelerates queries filtering by:
  1. `order_month`
  2. `order_month AND order_status`
  3. `order_month AND order_status AND brand`
  It **cannot** be used for a query filtering only by `brand` (because the leading column `order_month` is skipped).

## 2. Reading MySQL `EXPLAIN` Plans
Prefix any query with `EXPLAIN` (or `EXPLAIN ANALYZE` in MySQL 8.0.18+) and inspect:
- **`type` (Access Type, from best to worst)**: `system` -> `const` (PK/Unique lookup) -> `eq_ref` (PK join) -> `ref` (non-unique index lookup) -> `range` (index range scan) -> `index` (full index scan) -> **`ALL` (Full Table Scan — needs optimization on large tables)**.
- **`key`**: The index actually chosen by the optimizer (`NULL` if no index used).
- **`rows`**: Estimated number of rows examined.
- **`Extra`**: Watch out for `Using filesort` (extra sort pass) and `Using temporary` (temp table created for `GROUP BY`/`DISTINCT`); aim for `Using index` (covering index).

## 3. Common Query Optimization Mistakes
1. **Wrapping Indexed Columns in Functions (Non-Sargable Predicates)**:
   - Bad: `WHERE YEAR(created_on) = 2026 AND MONTH(created_on) = 3` (forces a Full Table Scan across all rows!).
   - Good (Sargable): `WHERE created_on >= '2026-03-01 00:00:00' AND created_on < '2026-04-01 00:00:00'` (uses an index range scan on `idx_created_on`).
2. **Leading Wildcard in `LIKE`**: `WHERE style_name LIKE '%Top%'` cannot use a B-Tree index; prefix search `LIKE 'SYN_BRAND%'` can.
3. **Using `SELECT *` on Wide Tables**: `myntra_order_master` has 43 columns (and `PG Forward Settled.csv` has 165 columns!). Reading all columns defeats covering indexes and floods buffer-pool memory.
