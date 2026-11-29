-- =============================================================================
-- Project 01: Employee Management and Salary Analysis - Views
-- =============================================================================

USE proj01_employee_analysis;

-- 1. Departmental Compensation & Headcount Scorecard View
CREATE OR REPLACE VIEW vw_department_compensation_summary AS
SELECT
    e.dept_id,
    COALESCE(d.dept_name, '[Unmapped Department 40]') AS dept_name,
    COUNT(e.emp_id) AS headcount,
    ROUND(MIN(e.salary), 2) AS min_salary,
    ROUND(AVG(e.salary), 2) AS avg_salary,
    ROUND(MAX(e.salary), 2) AS max_salary,
    ROUND(SUM(e.salary), 2) AS total_department_payroll
FROM employees AS e
LEFT JOIN departments AS d ON e.dept_id = d.dept_id
GROUP BY e.dept_id, d.dept_name;

-- 2. Employee Salary Ranking & Peer Comparison View
CREATE OR REPLACE VIEW vw_employee_salary_rankings AS
SELECT
    e.emp_id,
    e.emp_name,
    e.dept_id,
    COALESCE(d.dept_name, '[Unmapped Department 40]') AS dept_name,
    e.salary,
    e.hire_date,
    ROW_NUMBER() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC, e.emp_id ASC) AS dept_row_number,
    RANK() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS dept_rank,
    DENSE_RANK() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS dept_dense_rank,
    ROUND(AVG(e.salary) OVER (PARTITION BY e.dept_id), 2) AS dept_avg_salary,
    ROUND(e.salary - AVG(e.salary) OVER (PARTITION BY e.dept_id), 2) AS variance_from_dept_avg
FROM employees AS e
LEFT JOIN departments AS d ON e.dept_id = d.dept_id;
