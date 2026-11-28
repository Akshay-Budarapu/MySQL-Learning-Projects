-- Topic: Aggregate Functions (COUNT, SUM, AVG, MIN, MAX)
-- Difficulty: Intermediate
-- Purpose: Compute comprehensive compensation statistics across the 10,291-row Montgomery County salary dataset.
-- Original Archive Reference: a01_es.sql (10,291 rows)
-- Provenance: Newly developed supplementary query verified against a01_es.

SELECT
    COUNT(*) AS total_employees,
    COUNT(DISTINCT Department) AS distinct_departments,
    ROUND(AVG(Base_Salary), 2) AS avg_base_salary,
    ROUND(MIN(Base_Salary), 2) AS min_base_salary,
    ROUND(MAX(Base_Salary), 2) AS max_base_salary,
    ROUND(SUM(COALESCE(Overtime_Pay, 0)), 2) AS total_overtime_paid,
    ROUND(AVG(Base_Salary + COALESCE(Overtime_Pay, 0) + COALESCE(Longevity_Pay, 0)), 2) AS avg_total_comp
FROM a01_es;
