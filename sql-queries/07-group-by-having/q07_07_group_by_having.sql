-- Topic: GROUP BY and HAVING
-- Difficulty: Intermediate
-- Purpose: Identify large departments (headcount >= 300) whose average base salary exceeds $85,000.
-- Original Archive Reference: a01_es.sql (10,291 rows)
-- Provenance: Newly developed supplementary query demonstrating WHERE (row filter) vs HAVING (group filter).

SELECT
    Department AS dept_code,
    Department_Name AS dept_name,
    COUNT(*) AS headcount,
    ROUND(AVG(Base_Salary), 2) AS avg_base_salary,
    ROUND(SUM(Overtime_Pay), 2) AS total_overtime
FROM a01_es
WHERE Base_Salary > 0
GROUP BY Department, Department_Name
HAVING
    COUNT(*) >= 300
    AND AVG(Base_Salary) > 85000
ORDER BY avg_base_salary DESC;
