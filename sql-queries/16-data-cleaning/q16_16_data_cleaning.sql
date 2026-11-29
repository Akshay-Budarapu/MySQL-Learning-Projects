-- Topic: Data Cleaning with SQL
-- Difficulty: Advanced
-- Purpose: Identify and remove 13 duplicate employee rows in zero_employee_records.
-- Preserve the canonical row with the lowest emp_id.
-- Original Archive Reference: zero_employee_records.sql (20 rows -> 7 distinct employees)
-- Provenance: Newly developed data cleaning script verified against zero_employee_records.

WITH cte_ranked_records AS (
    SELECT
        emp_id,
        TRIM(emp_name) AS emp_name,
        TRIM(department) AS department,
        TRIM(city) AS city,
        salary,
        joining_date,
        ROW_NUMBER() OVER (
            PARTITION BY TRIM(emp_name), TRIM(department), TRIM(city), salary, joining_date
            ORDER BY emp_id ASC
        ) AS duplicate_rank
    FROM zero_employee_records
)

SELECT
    emp_id,
    emp_name,
    department,
    city,
    salary,
    joining_date
FROM cte_ranked_records
WHERE duplicate_rank = 1
ORDER BY emp_id;
