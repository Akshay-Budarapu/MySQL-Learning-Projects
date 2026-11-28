-- =============================================================================
-- Project 01: Employee Management and Salary Analysis - Sample Data
-- =============================================================================

USE proj01_employee_analysis;

INSERT INTO departments (dept_id, dept_name) VALUES
(10, 'IT'),
(20, 'HR'),
(30, 'Finance');

INSERT INTO employees (emp_id, emp_name, dept_id, salary, hire_date) VALUES
(101, 'Akshay', 10, 50000.00, '2020-01-15'),
(102, 'Ravi',   10, 65000.00, '2019-03-20'),
(103, 'Priya',  10, 65000.00, '2021-06-10'),
(104, 'Neha',   10, 45000.00, '2022-02-18'),
(105, 'Amit',   20, 70000.00, '2018-07-12'),
(106, 'Sneha',  20, 55000.00, '2020-11-25'),
(107, 'Karan',  20, 55000.00, '2021-09-30'),
(108, 'Rohit',  30, 70000.00, '2017-05-14'),
(109, 'Vikas',  30, 80000.00, '2016-08-19'),
(110, 'Anjali', 30, 80000.00, '2019-12-01'),
(111, 'Arjun',  40, 50000.00, '2022-04-10'),
(112, 'Meera',  40, 55000.00, '2023-01-20');

INSERT INTO dept_hierarchy (dept_id, dept_name) VALUES
(1, 'HR'),
(2, 'IT'),
(3, 'Finance'),
(4, 'Marketing'),
(5, 'Operations');

-- Insert top-level managers first so self-referencing FK succeeds
INSERT INTO emp_hierarchy (emp_id, emp_name, salary, dept_id, manager_id, email) VALUES
(101, 'Rahul', 60000.00, 2, NULL, 'rahul@gmail.com'),
(105, 'Vikas', 80000.00, 2, NULL, 'vikas@gmail.com'),
(102, 'Priya', 45000.00, 1, 101,  'priya@gmail.com'),
(103, 'Amit',  70000.00, 2, 101,  'amit@gmail.com'),
(104, 'Neha',  55000.00, 3, 103,  'neha@gmail.com'),
(106, 'Sneha', 50000.00, 4, 105,  'sneha@gmail.com'),
(107, 'Karan', 48000.00, 1, 102,  'karan@gmail.com'),
(108, 'Pooja', 62000.00, 3, 104,  'pooja@gmail.com'),
(109, 'Rohit', 75000.00, 2, 105,  'rohit@gmail.com'),
(110, 'Anjali',52000.00, 4, 106,  'anjali@gmail.com');

-- Representative rows from a01_es.sql / a03_employee_salaries.sql public benchmark
INSERT INTO public_salary_benchmark
(department_code, department_name, division, gender, base_salary, overtime_pay, longevity_pay, grade)
VALUES
('ABS', 'Alcohol Beverage Services', 'ABS 85 Administration', 'M', 175873.00, 0.00, 0.00, 'M2'),
('ABS', 'Alcohol Beverage Services', 'ABS 85 Administration', 'M', 145613.36, 0.00, 0.00, 'M3'),
('ABS', 'Alcohol Beverage Services', 'ABS 85 Administration', 'F', 136970.00, 0.00, 0.00, 'M3'),
('ABS', 'Alcohol Beverage Services', 'ABS 85 Beer Delivery',  'M', 54028.00, 8450.25, 1200.00, 'G15'),
('POL', 'Department of Police',      'MSB Communications',    'F', 97859.00, 14200.00, 2100.00, 'P4'),
('FRS', 'Fire and Rescue Services',  'FRS Operations',        'M', 112400.00, 22500.00, 3400.00, 'F3');
