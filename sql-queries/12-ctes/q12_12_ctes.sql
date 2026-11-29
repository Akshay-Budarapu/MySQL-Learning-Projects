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
