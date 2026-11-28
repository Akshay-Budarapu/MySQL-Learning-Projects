-- Topic: Window Functions (DENSE_RANK, LAG, Running Totals)
-- Difficulty: Advanced
-- Purpose: Rank employees by salary within each department and compute salary gap from the department leader.
-- Original Archive Reference: a06_employees.sql (12 rows)
-- Provenance: Newly developed supplementary query verified against a06_employees.

SELECT
    emp_id,
    emp_name,
    dept_id,
    salary,
    DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS dept_salary_rank,
    ROUND(AVG(salary) OVER (PARTITION BY dept_id), 2) AS dept_avg_salary,
    ROUND(salary - AVG(salary) OVER (PARTITION BY dept_id), 2) AS diff_from_dept_avg,
    MAX(salary) OVER (PARTITION BY dept_id) - salary AS gap_from_top_earner
FROM a06_employees
ORDER BY dept_id, dept_salary_rank, emp_id;
