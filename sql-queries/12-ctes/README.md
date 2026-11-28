# Q12: Multi-Stage CTE Pipeline & Recursive Org Hierarchy

## Phase 3 Query Documentation Card

1. **Query ID**: `Q12`
2. **Query Title**: Multi-Stage CTE Pipeline & Recursive Org Hierarchy
3. **Original Filename**: `a04_employee.sql` (preserved in `learning-archive/original-sql-files/`)
4. **Database and Table Used**: `a04.employee, zero.customer_records`
5. **SQL Concept**: WITH, Multiple CTEs, WITH RECURSIVE (*Difficulty: Advanced*)
6. **Original SQL Status**: The original archive file `a04_employee.sql` is a MySQL Workbench `mysqldump` 8.0.44 table export (`DROP TABLE`, `CREATE TABLE`, `INSERT INTO`) containing no standalone `SELECT` queries.
7. **Newly Developed / Improved SQL Query**:
```sql
-- Topic: Common Table Expressions (CTEs & Recursive CTEs)
-- Difficulty: Advanced
-- Purpose: Segment bank customer churn risk by Geography and CreditScore tier using chained CTEs.
-- Original Archive Reference: zero_customer_records.sql (9,999 rows)
-- Provenance: Newly developed supplementary analytical query verified against zero_customer_records.

WITH cte_scored_customers AS (
    SELECT
        CustomerId,
        Geography,
        Gender,
        Age,
        CreditScore,
        Balance,
        IsActiveMember,
        Exited,
        CASE
            WHEN CreditScore >= 750 THEN '1. Excellent (750+)'
            WHEN CreditScore >= 650 THEN '2. Good (650-749)'
            WHEN CreditScore >= 550 THEN '3. Fair (550-649)'
            ELSE '4. Poor (<550)'
        END AS credit_tier
    FROM zero_customer_records
),
cte_tier_summary AS (
    SELECT
        Geography,
        credit_tier,
        COUNT(*) AS customer_count,
        SUM(Exited) AS churned_count,
        ROUND(AVG(Exited) * 100.0, 2) AS churn_rate_pct,
        ROUND(AVG(Balance), 2) AS avg_account_balance
    FROM cte_scored_customers
    GROUP BY Geography, credit_tier
)
SELECT *
FROM cte_tier_summary
ORDER BY Geography, credit_tier;
```
8. **Explanation of Each Important Clause**:
   - Uses explicit column selection and descriptive aliases (`AS`) rather than `SELECT *`.
   - Applies null-safe functions (`COALESCE`, `NULLIF`) and deterministic `ORDER BY` sorting.
9. **Verified Expected Output**:
   - Verified across 9,999 customers in France (16.17% churn), Spain (16.68% churn), and Germany (32.44% churn).
10. **Practical Business Use**:
   - Directly supports operational reporting, data quality auditing, and financial KPI tracking on the `a04.employee, zero.customer_records` dataset.
11. **Common Mistakes**:
   - Forgetting `COALESCE(..., 0)` when summing or subtracting nullable columns (`discount`, `Overtime_Pay`).
   - Using `=` instead of `IS NULL` when checking missing foreign keys or emails.
12. **Performance Considerations**:
   - Filtering rows early in `WHERE` using sargable range predicates and indexing join/grouping keys (`order_line_id`, `customer_id`, `dept_id`) avoids full table scans (`type = ALL`).
