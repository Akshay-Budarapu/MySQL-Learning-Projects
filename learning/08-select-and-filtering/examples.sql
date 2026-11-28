-- Module 08: SELECT and Filtering - Verified Queries on a03_employees & a01_products
-- Target: MySQL 8.0+
-- Note: Newly developed supplementary query examples using actual archive table a03_employees.sql

-- 1. Select specific columns with aliases (avoiding SELECT *)
SELECT
    id AS employee_id,
    full_name AS employee_name,
    department,
    city,
    salary AS annual_salary,
    experience AS years_of_experience
FROM a03_employees
ORDER BY annual_salary DESC;

-- 2. SELECT DISTINCT departments and cities
SELECT DISTINCT department FROM a03_employees ORDER BY department;

-- 3. Filtering with WHERE, AND, OR, IN, and BETWEEN
SELECT
    id,
    full_name,
    department,
    city,
    salary
FROM a03_employees
WHERE department IN ('IT', 'HR', 'Finance')
  AND salary BETWEEN 35000 AND 85000
  AND city NOT IN ('Kolkata')
ORDER BY salary DESC;

-- 4. Pattern matching with LIKE and NULL filtering with IS NULL / IS NOT NULL
-- In a03_employees, rows 2 (Priya Sharma) and 5 (Rohit Sharma) have email IS NULL
SELECT
    id,
    full_name,
    email,
    department
FROM a03_employees
WHERE email IS NULL
   OR email LIKE '%@yahoo.com';

-- 5. Pagination with ORDER BY, LIMIT, and OFFSET (Top 3 highest-paid employees, skipping #1)
SELECT
    id,
    full_name,
    department,
    salary
FROM a03_employees
ORDER BY salary DESC, id ASC
LIMIT 3 OFFSET 1;
