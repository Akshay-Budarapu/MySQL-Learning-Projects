-- =============================================================================
-- Project 01: Employee Management and Salary Analysis - Analytical Queries
-- =============================================================================

USE proj01_employee_analysis;

-- Section 1: Department Compensation Rollup (Preserving Unmapped dept_id = 40)
SELECT * FROM vw_department_compensation_summary ORDER BY avg_salary DESC;  -- noqa: AM04

-- Section 2: Window Ranking Comparison (ROW_NUMBER vs RANK vs DENSE_RANK on Tied Salaries)
SELECT * FROM vw_employee_salary_rankings ORDER BY dept_id, dept_dense_rank, emp_id;  -- noqa: AM04

-- Section 3: Second-Highest Distinct Salary Across the Company (DENSE_RANK = 2 -> Rs. 70,000.00)
WITH cte_company_ranks AS (
    SELECT
        emp_id,
        emp_name,
        dept_id,
        salary,
        DENSE_RANK() OVER (ORDER BY salary DESC) AS company_salary_rank
    FROM employees
)

SELECT
    emp_id,
    emp_name,
    dept_id,
    salary
FROM cte_company_ranks
WHERE company_salary_rank = 2
ORDER BY emp_id;

-- Section 4: Employees Earning Strictly Above Their Department Average
SELECT
    emp_id,
    emp_name,
    dept_id,
    dept_name,
    salary,
    dept_avg_salary,
    variance_from_dept_avg
FROM vw_employee_salary_rankings
WHERE variance_from_dept_avg > 0
ORDER BY dept_id ASC, salary DESC;

-- Section 5: Recursive Organizational Hierarchy & Reporting Chain (WITH RECURSIVE)
WITH RECURSIVE cte_org_chart AS (
    SELECT
        emp_id,
        emp_name,
        manager_id,
        dept_id,
        salary,
        1 AS hierarchy_depth,
        CAST(emp_name AS CHAR(255)) AS reporting_path
    FROM emp_hierarchy
    WHERE manager_id IS NULL

    UNION ALL

    SELECT
        e.emp_id,
        e.emp_name,
        e.manager_id,
        e.dept_id,
        e.salary,
        oc.hierarchy_depth + 1 AS hierarchy_depth,
        CONCAT(oc.reporting_path, ' -> ', e.emp_name) AS reporting_path
    FROM emp_hierarchy AS e
    INNER JOIN cte_org_chart AS oc ON e.manager_id = oc.emp_id
)

SELECT
    oc.emp_id,
    oc.emp_name,
    dh.dept_name,
    oc.salary,
    oc.hierarchy_depth,
    oc.reporting_path
FROM cte_org_chart AS oc
INNER JOIN dept_hierarchy AS dh ON oc.dept_id = dh.dept_id
ORDER BY oc.reporting_path;

-- Section 6: Empty Department Detection (Anti-Join finding 'Operations', dept_id = 5)
SELECT
    dh.dept_id,
    dh.dept_name
FROM dept_hierarchy AS dh
LEFT JOIN emp_hierarchy AS eh ON dh.dept_id = eh.dept_id
WHERE eh.emp_id IS NULL;
