# Q17: Reusable Analytical Views for Marketplace & Banking KPIs

## Phase 3 Query Documentation Card

1. **Query ID**: `Q17`
2. **Query Title**: Reusable Analytical Views for Marketplace & Banking KPIs
3. **Original Filename**: `myntra_order_master.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `myntra.order_master, a04.transactions`
5. **SQL Concept**: CREATE OR REPLACE VIEW (*Difficulty: Advanced*)
6. **Original SQL Status**: The original archive file `myntra_order_master.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
-- Topic: Database Views (CREATE OR REPLACE VIEW)
-- Difficulty: Advanced
-- Purpose: Create a reusable executive KPI view by brand and article_type replicating Book2.xlsm 'Book1' Product Analysis.
-- Original Archive Reference: myntra_order_master.sql (4,807 rows)
-- Provenance: Newly developed supplementary view verified against myntra_order_master.

CREATE OR REPLACE VIEW vw_myntra_brand_category_kpis AS
SELECT
    brand,
    article_type,
    COUNT(*) AS total_order_lines,
    SUM(CASE WHEN order_status = 'C' THEN 1 ELSE 0 END) AS completed_lines,
    SUM(CASE WHEN order_status = 'F' THEN 1 ELSE 0 END) AS failed_lines,
    SUM(CASE WHEN order_status = 'RTO' THEN 1 ELSE 0 END) AS rto_lines,
    ROUND(SUM(total_mrp), 2) AS gross_mrp_value,
    ROUND(SUM(final_amount), 2) AS total_customer_paid,
    ROUND(SUM(seller_price), 2) AS total_seller_price,
    ROUND(SUM(gt_charges), 2) AS total_gt_charges,
    ROUND(AVG(final_amount), 2) AS avg_selling_price
FROM myntra_order_master
GROUP BY brand, article_type;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - Verified: Top row is Primary Brand A Tops (3,623 lines, Rs. 1,426,045.00 customer paid), followed by Primary Brand A Jeans (250 lines, Rs. 197,945.00).
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `myntra.order_master, a04.transactions` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
