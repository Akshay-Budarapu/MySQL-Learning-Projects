-- =============================================================================
-- Project 06: Data Cleaning and Bank Customer Churn Analysis - Views
-- =============================================================================

USE proj06_data_cleaning_churn;

-- 1. Standardized CleanData View (stripping leading commas, extra spaces, and empty dates)
CREATE OR REPLACE VIEW vw_cleandata_standardized AS
SELECT
    UPPER(TRIM(Name)) AS clean_name,
    TRIM(Gender) AS gender,
    TRIM(Relative) AS relative_name,
    TRIM(REPLACE(REPLACE(Address, ',  ,', ''), ', ,', '')) AS clean_address,
    AgeStart AS age_start,
    AgeEnd AS age_end,
    HeightStart AS height_cm_min,
    HeightEnd AS height_cm_max,
    CASE
        WHEN Built = 'normalmedium' THEN 'Normal / Medium'
        ELSE CONCAT(UPPER(SUBSTR(TRIM(Built), 1, 1)), LOWER(SUBSTR(TRIM(Built), 2)))
    END AS body_build,
    STR_TO_DATE(NULLIF(TRIM(Date), ''), '%d-%m-%Y') AS report_date,
    TRIM(Dist) AS district,
    UPPER(TRIM(State)) AS state
FROM cleandata_staging;

-- 2. Geographic Customer Churn KPI View
CREATE OR REPLACE VIEW vw_geography_churn_kpis AS
SELECT
    Geography,
    COUNT(*) AS total_customers,
    SUM(Exited) AS churned_customers,
    ROUND(AVG(Exited) * 100.0, 2) AS churn_rate_pct,
    ROUND(AVG(CreditScore), 1) AS avg_credit_score,
    ROUND(AVG(Balance), 2) AS avg_balance,
    ROUND(AVG(EstimatedSalary), 2) AS avg_estimated_salary
FROM customer_records
GROUP BY Geography;
