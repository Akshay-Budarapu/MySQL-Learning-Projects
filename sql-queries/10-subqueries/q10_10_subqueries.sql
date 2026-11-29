-- Topic: Subqueries (Correlated Subquery & NOT EXISTS)
-- Difficulty: Intermediate
-- Purpose: Find employees earning above their department's average salary.
-- Original Archive Reference: a06_employees.sql (12 rows)
-- Provenance: Newly developed supplementary query verified against a06_employees.

SELECT
    e.emp_id,
    e.emp_name,
    e.dept_id,
    e.salary,
    (
        SELECT ROUND(AVG(e2.salary), 2)
        FROM a06_employees AS e2
        WHERE e2.dept_id = e.dept_id
    ) AS dept_avg_salary
FROM a06_employees AS e
WHERE
    e.salary > (
        SELECT AVG(e2.salary)
        FROM a06_employees AS e2
        WHERE e2.dept_id = e.dept_id
    )
ORDER BY e.dept_id ASC, e.salary DESC;
