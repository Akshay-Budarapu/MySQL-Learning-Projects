-- =============================================================================
-- Project 06: Data Cleaning and Bank Customer Churn Analysis - Sample Data
-- =============================================================================

USE proj06_data_cleaning_churn;

-- 1. Seed raw employee_records (20 rows containing 13 duplicate records across 7 unique employees)
INSERT INTO employee_records VALUES
(101, 'Rahul', 'IT', 'Delhi', 60000, '2022-03-15'),
(102, 'Neha', 'HR', 'Mumbai', 50000, '2021-06-10'),
(103, 'Amit', 'IT', 'Delhi', 60000, '2022-03-15'),
(104, 'Pooja', 'Finance', 'Pune', 70000, '2020-01-20'),
(105, 'Rahul', 'IT', 'Delhi', 60000, '2022-03-15'),
(106, 'Karan', 'HR', 'Mumbai', 52000, '2023-02-11'),
(107, 'Neha', 'HR', 'Mumbai', 50000, '2021-06-10'),
(108, 'Sneha', 'IT', 'Bangalore', 65000, '2022-08-19'),
(109, 'Amit', 'Finance', 'Delhi', 75000, '2019-11-01'),
(110, 'Karan', 'HR', 'Mumbai', 52000, '2023-02-11'),
(111, 'Rahul', 'IT', 'Delhi', 60000, '2022-03-15'),
(112, 'Neha', 'HR', 'Mumbai', 50000, '2021-06-10'),
(113, 'Amit', 'IT', 'Delhi', 60000, '2022-03-15'),
(114, 'Pooja', 'Finance', 'Pune', 70000, '2020-01-20'),
(115, 'Karan', 'HR', 'Mumbai', 52000, '2023-02-11'),
(116, 'Sneha', 'IT', 'Bangalore', 65000, '2022-08-19'),
(117, 'Rahul', 'IT', 'Delhi', 60000, '2022-03-15'),
(118, 'Neha', 'HR', 'Mumbai', 50000, '2021-06-10'),
(119, 'Amit', 'Finance', 'Delhi', 75000, '2019-11-01'),
(120, 'Karan', 'HR', 'Mumbai', 52000, '2023-02-11');

-- 2. Seed raw employees_record (8 rows with '@gmil.com', '-4912' phone corruption, and self-manager cycle)
INSERT INTO employees_record VALUES
(1, 'Alice Johnson', 'alice@example.com', '555-1111', 'HR', 55000.00, 1, '2021-03-15'),
(2, 'Bob Smith', 'bobsmith123@gmil.com', '555-2222', 'IT', 70000.00, 1, '2020-07-01'),
(3, 'Charlie Brown', 'charlie@example.com', '-4912', 'Finance', 12000.00, 1, '2019-11-20'),
(4, 'Diana Prince', 'diana@example.com', '555-3333', 'IT', 85000.00, 2, '2018-05-10'),
(5, 'Ethan Hunt', 'ethanhunt987@gmail.com', '-3393', 'Security', 90000.00, 2, '2022-01-05'),
(6, 'Fiona Green', 'fiona@example.com', '555-4444', 'HR', 12000.00, 1, '2020-09-30'),
(7, 'George White', 'george@example.com', '-3171', 'Marketing', 60000.00, 3, '2021-06-18'),
(8, 'Hannah Lee', 'hannahlee456@gmail.com', '555-5555', 'Marketing', 58000.00, 3, '2023-02-12');

-- 3. Seed raw users (6 rows with duplicate emails)
INSERT INTO users VALUES
(1, 'abc@gmail.com'), (2, 'xyz@gmail.com'), (3, 'abc@gmail.com'),
(4, 'test@gmail.com'), (5, 'xyz@gmail.com'), (6, 'hello@gmail.com');

-- 4. Seed synthetic cleandata_staging
INSERT INTO cleandata_staging VALUES
(
    'AARAV SYNTHETIC',
    'Male',
    ' RAJESH KUMAR',
    ',  , UNIT 101 SYNTHETIC ENCLAVE BLOCK A SAMPLE CITY',
    18,
    19,
    165,
    170,
    'normalmedium',
    '12-01-2026',
    'SYNTHETIC_NORTH_WEST',
    'DELHI'
),
(
    'DIYA SYNTHETIC',
    'Female',
    ' SURESH VERMA',
    ', , UNIT 202 SYNTHETIC PARK AVENUE BLOCK B SAMPLE CITY',
    21,
    22,
    155,
    160,
    'thin',
    '',
    'NORTH',
    'DELHI'
),
(
    'KABIR SYNTHETIC',
    'Male',
    ' MANOJ SHARMA',
    ',  , UNIT 303 SYNTHETIC GARDENS BLOCK C SAMPLE CITY',
    25,
    26,
    170,
    175,
    'medium',
    '19-02-2026',
    'SYNTHETIC_SOUTH_WEST',
    'DELHI'
),
(
    'MEERA SYNTHETIC',
    'Female',
    ' ANIL GUPTA',
    ' ,  , UNIT 404 SYNTHETIC HEIGHTS BLOCK D SAMPLE CITY',
    19,
    20,
    158,
    162,
    'normalmedium',
    '',
    'SOUTH EAST',
    'DELHI'
),
(
    'ROHAN SYNTHETIC',
    'Male',
    ' VIKRAM SINGH',
    ', , UNIT 505 SYNTHETIC PLAZA BLOCK E SAMPLE CITY',
    30,
    31,
    172,
    176,
    'strong',
    '05-03-2026',
    'WEST',
    'DELHI'
);

-- 5. Populate Cleaned Target Tables non-destructively
INSERT INTO employee_records_cleaned (emp_id, emp_name, department, city, salary, joining_date)
SELECT
    emp_id,
    emp_name,
    department,
    city,
    salary,
    joining_date
FROM (
    SELECT
        emp_id,
        TRIM(emp_name) AS emp_name,
        TRIM(department) AS department,
        TRIM(city) AS city,
        salary,
        joining_date,
        ROW_NUMBER() OVER (
            PARTITION BY TRIM(emp_name), TRIM(department), TRIM(city), salary, joining_date
            ORDER BY emp_id ASC
        ) AS rn
    FROM employee_records
) AS cte_dedup
WHERE rn = 1;

INSERT INTO employees_record_cleaned
SELECT
    emp_id,
    TRIM(name) AS name,
    LOWER(REPLACE(TRIM(email), '@gmil.com', '@gmail.com')) AS email,
    CASE WHEN phone LIKE '-%' THEN NULL ELSE TRIM(phone) END AS phone,
    TRIM(department) AS department,
    salary,
    CASE WHEN salary = 12000.00 THEN 1 ELSE 0 END AS is_default_placeholder_salary,
    CASE WHEN manager_id = emp_id THEN NULL ELSE manager_id END AS manager_id,
    hire_date
FROM employees_record;

INSERT INTO users_cleaned (user_id, email)
SELECT
    user_id,
    email
FROM (
    SELECT
        user_id,
        LOWER(TRIM(email)) AS email,
        ROW_NUMBER() OVER (PARTITION BY LOWER(TRIM(email)) ORDER BY user_id ASC) AS rn
    FROM users
) AS cte_u
WHERE rn = 1;

-- 6. Seed representative rows from zero_customer_records.sql so standalone queries & tests run immediately
-- (For full 9,999-row analysis, run: SOURCE learning-archive/original-sql-files/zero_customer_records.sql)
INSERT INTO customer_records VALUES
(1, 15634602, 'Hargrave', 619, 'France', 'Female', 42, 2, 0.00, 1, 1, 1, 101348.88, 1, 1, 2, 'DIAMOND', 464),
(2, 15647311, 'Hill', 608, 'Spain', 'Female', 41, 1, 83807.86, 1, 0, 1, 112542.58, 0, 1, 3, 'DIAMOND', 456),
(3, 15619304, 'Onio', 502, 'France', 'Female', 42, 8, 159660.80, 3, 1, 0, 113931.57, 1, 1, 3, 'DIAMOND', 377),
(4, 15701354, 'Boni', 699, 'France', 'Female', 39, 1, 0.00, 2, 0, 0, 93826.63, 0, 0, 5, 'GOLD', 350),
(5, 15737888, 'Mitchell', 850, 'Spain', 'Female', 43, 2, 125510.82, 1, 1, 1, 79084.10, 0, 0, 5, 'GOLD', 425),
(6, 15574012, 'Chu', 645, 'Spain', 'Male', 44, 8, 113755.78, 2, 1, 0, 149756.71, 1, 1, 5, 'DIAMOND', 484),
(7, 15592531, 'Bartlett', 822, 'France', 'Male', 50, 7, 0.00, 2, 1, 1, 10062.80, 0, 0, 2, 'SILVER', 206),
(8, 15656148, 'Obinna', 376, 'Germany', 'Female', 29, 4, 115046.74, 4, 1, 0, 119346.88, 1, 1, 2, 'DIAMOND', 282),
(9, 15792365, 'He', 501, 'France', 'Male', 44, 4, 142051.07, 2, 0, 1, 74940.50, 0, 0, 3, 'GOLD', 251),
(10, 15592389, 'H?', 684, 'France', 'Male', 27, 2, 134603.88, 1, 1, 1, 71725.73, 0, 0, 3, 'GOLD', 342),
(11, 15767821, 'Bearce', 528, 'France', 'Male', 31, 6, 102016.72, 2, 0, 0, 80181.12, 0, 0, 3, 'GOLD', 264),
(12, 15737173, 'Andrews', 497, 'Spain', 'Male', 24, 3, 0.00, 2, 1, 0, 76390.01, 0, 0, 3, 'GOLD', 249),
(13, 15632264, 'Kay', 476, 'France', 'Female', 34, 10, 0.00, 2, 1, 0, 26260.98, 0, 0, 3, 'SILVER', 119),
(14, 15691483, 'Chin', 549, 'France', 'Female', 25, 5, 0.00, 2, 0, 0, 190857.79, 0, 0, 3, 'PLATINUM', 549),
(15, 15600882, 'Scott', 635, 'Germany', 'Female', 35, 7, 130867.90, 1, 1, 0, 65951.65, 1, 1, 2, 'GOLD', 318);
