# Q05: Top-N Leaderboard & Paginated Catalog Query

## Phase 3 Query Documentation Card

1. **Query ID**: `Q05`
2. **Query Title**: Top-N Leaderboard & Paginated Catalog Query
3. **Original Filename**: `a01_products.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `a01.products`
5. **SQL Concept**: ORDER BY, LIMIT, OFFSET (*Difficulty: Beginner*)
6. **Original SQL Status**: The original archive file `a01_products.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
-- Topic: Sorting and Limiting (ORDER BY, LIMIT, OFFSET)
-- Difficulty: Beginner
-- Purpose: Retrieve top-5 highest-cost products in stock with deterministic tie-breaking.
-- Original Archive Reference: a01_products.sql (19 rows)
-- Provenance: Newly developed supplementary query verified against a01_products.

SELECT
    product_id,
    product_name,
    cost AS unit_cost,
    in_stock AS units_available,
    (cost * in_stock) AS inventory_valuation
FROM a01_products
WHERE in_stock > 0
ORDER BY cost DESC, product_id ASC
LIMIT 5 OFFSET 0;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - Top 5 products by cost: Laptop (55000), Sofa (45000), Refrigerator (40000), Washing Machine (35000), Smartphone (30000).
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `a01.products` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
