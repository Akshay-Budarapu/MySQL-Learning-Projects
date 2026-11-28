-- Module 12: Subqueries (Single-Row, Multi-Row, Correlated, EXISTS/NOT EXISTS, ANY/ALL)
-- Target: MySQL 8.0+
-- Note: Newly developed supplementary queries verified against a03, a04, and a06 tables

-- 1. Single-row scalar subquery: Employees in a03_employees earning above company average (Rs. 53,900.00)
SELECT
    id,
    full_name,
    department,
    salary,
    ROUND(salary - (SELECT AVG(salary) FROM a03_employees), 2) AS diff_from_company_avg
FROM a03_employees
WHERE salary > (SELECT AVG(salary) FROM a03_employees)
ORDER BY salary DESC;

-- 2. Correlated subquery: Employees in a06_employees earning strictly above their OWN department's average salary
SELECT
    e1.emp_id,
    e1.emp_name,
    e1.dept_id,
    e1.salary,
    (
        SELECT ROUND(AVG(e2.salary), 2)
        FROM a06_employees e2
        WHERE e2.dept_id = e1.dept_id
    ) AS dept_avg_salary
FROM a06_employees e1
WHERE e1.salary > (
    SELECT AVG(e2.salary)
    FROM a06_employees e2
    WHERE e2.dept_id = e1.dept_id
)
ORDER BY e1.dept_id, e1.salary DESC;

-- 3. NOT EXISTS vs NOT IN with NULL values on a03_customers & a03_orders
-- Because a03_orders has NULL customer_id on orders 105 and 107, NOT EXISTS safely returns Karan (5), Rohit (7), and Anjali (8)
SELECT
    c.customer_id,
    c.customer_name,
    c.city
FROM a03_customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM a03_orders o
    WHERE o.customer_id = c.customer_id
)
ORDER BY c.customer_id;

-- 4. ALL / ANY comparison: Find employees in a06_emp earning more than ALL employees in dept_id = 1 (HR)
SELECT
    emp_id,
    emp_name,
    dept_id,
    salary
FROM a06_emp
WHERE salary > ALL (
    SELECT salary FROM a06_emp WHERE dept_id = 1
)
ORDER BY salary DESC;
