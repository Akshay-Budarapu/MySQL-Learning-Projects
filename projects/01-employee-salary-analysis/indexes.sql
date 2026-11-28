-- =============================================================================
-- Project 01: Employee Management and Salary Analysis - Indexing & Performance
-- =============================================================================

USE proj01_employee_analysis;

-- 1. Composite covering index for departmental salary rankings and average comparisons
-- Supports PARTITION BY dept_id ORDER BY salary DESC without a secondary table lookup
CREATE INDEX idx_employees_dept_salary ON employees (dept_id, salary DESC, emp_name);

-- 2. Index on self-referencing manager_id in emp_hierarchy to accelerate recursive CTE joins
-- (Note: fk_emp_hierarchy_manager also uses this index)
CREATE INDEX idx_emp_hierarchy_manager ON emp_hierarchy (manager_id, emp_id);

-- 3. Composite index on public_salary_benchmark for department rollups
CREATE INDEX idx_benchmark_dept_salary ON public_salary_benchmark (department_code, base_salary);

-- Verify execution plan for departmental window ranking using EXPLAIN
EXPLAIN
SELECT
    dept_id,
    emp_id,
    emp_name,
    salary,
    DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS dense_rnk
FROM employees;
