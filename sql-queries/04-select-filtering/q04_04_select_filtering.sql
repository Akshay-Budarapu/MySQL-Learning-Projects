-- Topic: SELECT and Filtering (WHERE, IN, BETWEEN, LIKE, IS NULL)
-- Difficulty: Beginner
-- Purpose: Filter employee records by department, salary band, and missing contact email.
-- Original Archive Reference: a03_employees.sql (10 rows)
-- Provenance: Newly developed supplementary query verified against a03_employees.

SELECT
    id AS employee_id,
    full_name,
    COALESCE(email, '[Email Missing]') AS contact_email,
    department,
    city,
    salary,
    experience
FROM a03_employees
WHERE
    department IN ('IT', 'HR', 'Finance')
    AND salary BETWEEN 30000 AND 90000
ORDER BY salary DESC, id ASC;
