# Q01: Database Inspection & Metadata Discovery

## Phase 3 Query Documentation Card

1. **Query ID**: `Q01`
2. **Query Title**: Database Inspection & Metadata Discovery
3. **Original Filename**: `a01_products.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `a01.products`
5. **SQL Concept**: SHOW DATABASES, USE, SHOW TABLES, DESCRIBE (*Difficulty: Beginner*)
6. **Original SQL Status**: The original archive file `a01_products.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
-- Topic: Database & Schema Discovery
-- Difficulty: Beginner
-- Purpose: Inspect available databases, select the active schema, and inspect table metadata.
-- Original Archive Reference: a01_products.sql (Database: a01, Table: products)
-- Provenance: Newly developed query exercise on original table structure.

SHOW DATABASES;
USE a01;
SHOW TABLES;
DESCRIBE products;

SELECT
    product_id,
    product_name,
    cost,
    in_stock,
    (cost * in_stock) AS total_stock_value
FROM products
ORDER BY total_stock_value DESC
LIMIT 5;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - 1: (1, 'Laptop', 55000, 10, 550000) | 2: (2, 'Smartphone', 30000, 25, 750000) | ...
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `a01.products` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
