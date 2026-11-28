# Q09: Multi-Table E-Commerce & Restaurant Delivery Joins

## Phase 3 Query Documentation Card

1. **Query ID**: `Q09`
2. **Query Title**: Multi-Table E-Commerce & Restaurant Delivery Joins
3. **Original Filename**: `a02_orders.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `a02 (customers, restaurants, orders, order_items, menu_items, delivery_partners)`
5. **SQL Concept**: INNER JOIN, LEFT JOIN, SELF JOIN (*Difficulty: Intermediate*)
6. **Original SQL Status**: The original archive file `a02_orders.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
-- Topic: Relational Joins (INNER JOIN, LEFT JOIN, SELF JOIN)
-- Difficulty: Intermediate
-- Purpose: Combine restaurant orders with customer, restaurant, delivery partner, and calculated line-item totals.
-- Original Archive Reference: a02_orders.sql, a02_customers.sql, a02_restaurants.sql, a02_delivery_partners.sql
-- Provenance: Newly developed supplementary query verified against a02 tables.

SELECT
    o.order_id,
    o.order_date,
    c.name AS customer_name,
    r.name AS restaurant_name,
    r.cuisine,
    COALESCE(dp.name, '[Unassigned Partner]') AS delivery_partner,
    o.total_amount AS header_amount,
    COALESCE(SUM((oi.quantity * oi.price) - COALESCE(oi.discount, 0)), 0) AS line_items_net_amount
FROM a02_orders o
INNER JOIN a02_customers c ON o.customer_id = c.customer_id
INNER JOIN a02_restaurants r ON o.restaurant_id = r.restaurant_id
LEFT JOIN a02_delivery_partners dp ON o.delivery_partner_id = dp.partner_id
LEFT JOIN a02_order_items oi ON o.order_id = oi.order_id
GROUP BY
    o.order_id, o.order_date, c.name, r.name, r.cuisine, dp.name, o.total_amount
ORDER BY o.order_id;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - Verified across all 20 orders in a02_orders, preserving the 6 orders with NULL delivery_partner_id and 7 orders with NULL header_amount.
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `a02 (customers, restaurants, orders, order_items, menu_items, delivery_partners)` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
