-- =============================================================================
-- Project 05: Retail and Regional Sales Data Analysis - Sample Data
-- =============================================================================

USE proj05_sales_analytics;

INSERT INTO products (product_id, product_name, cost, in_stock) VALUES
(1, 'Laptop', 55000.00, 10), (2, 'Smartphone', 30000.00, 25), (3, 'Headphones', 2100.00, 50),
(4, 'Refrigerator', 40000.00, 8), (5, 'Washing Machine', 35000.00, 6), (6, 'Microwave', 12000.00, 15),
(7, 'T-Shirt', 800.00, 100), (8, 'Jeans', 1500.00, 60), (9, 'Jacket', 3000.00, 40),
(11, 'Sandals', 1200.00, 90), (12, 'Sofa', 45000.00, 5), (13, 'Dining Table', 38000.00, 4),
(14, 'Chair', 2500.00, 45), (15, 'Bookshelf', 9000.00, 12), (16, 'Wrist Watch', 5000.00, 30),
(17, 'Backpack', 1800.00, 55), (18, 'Sunglasses', 2200.00, 40), (19, 'Perfume', 3500.00, 25),
(20, 'Water Bottle', 600.00, 120);

INSERT INTO sales_data VALUES
(
    1,
    '2024-01-05',
    'North',
    'Rahul',
    'Electronics',
    5,
    20000.00,
    15000.00,
    100000.00,
    5000.00,
    'Retail',
    'Card',
    'Online'
),
(
    2,
    '2024-01-06',
    'South',
    'Anita',
    'Furniture',
    2,
    30000.00,
    22000.00,
    60000.00,
    3000.00,
    'Corporate',
    'UPI',
    'Offline'
),
(3, '2024-01-07', 'East', 'Rahul', 'Electronics', 3, 18000.00, 14000.00, 54000.00, 2000.00, 'Retail', 'Cash', 'Online'),
(4, '2024-01-08', 'West', 'Vikas', 'Clothing', 10, 2000.00, 1200.00, 20000.00, 1000.00, 'Retail', 'Card', 'Offline'),
(
    5,
    '2024-01-08',
    'North',
    'Anita',
    'Furniture',
    1,
    35000.00,
    25000.00,
    35000.00,
    2500.00,
    'Corporate',
    'NetBanking',
    'Online'
),
(6, '2024-01-09', 'South', 'Rahul', 'Clothing', 8, 2500.00, 1500.00, 20000.00, 800.00, 'Retail', 'UPI', 'Offline'),
(
    7,
    '2024-01-09',
    'East',
    'Vikas',
    'Electronics',
    4,
    22000.00,
    16000.00,
    88000.00,
    4000.00,
    'Corporate',
    'Card',
    'Online'
),
(8, '2024-01-10', 'West', 'Anita', 'Clothing', 6, 1800.00, 1000.00, 10800.00, 600.00, 'Retail', 'Cash', 'Offline');

INSERT INTO store_sales VALUES
(1, 'Amit', 'Electronics', 12000.00, 2, 2022, 'North', 3000.00, 'Silver'),
(2, 'Neha', 'Clothing', 8000.00, 4, 2023, 'South', NULL, 'Gold'),
(3, 'Rahul', 'Electronics', 45000.00, 6, 2021, 'East', NULL, 'Gold'),
(4, 'Priya', 'Furniture', 30000.00, 3, 2022, 'West', 3000.00, 'Silver'),
(5, 'Karan', 'Clothing', 6000.00, 1, 2024, 'North', NULL, 'Silver'),
(6, 'Sneha', 'Furniture', 70000.00, 8, 2020, 'South', NULL, 'Platinum'),
(7, 'Vikas', 'Electronics', 15000.00, 2, 2021, 'West', 3000.00, 'Silver'),
(8, 'Anjali', 'Clothing', 25000.00, 5, 2022, 'East', NULL, 'Gold');

INSERT INTO employee_sales VALUES
(1, 'Amit', 'Electronics', 12000.00, 8, 2019, 'North', 500.00, NULL),
(2, 'Neha', 'Clothing', 8000.00, 5, 2021, 'South', 1000.00, NULL),
(3, 'Rahul', 'Electronics', 45000.00, 20, 2018, 'East', 1000.00, 'Promotion Eligible'),
(4, 'Priya', 'Furniture', 30000.00, 12, 2020, 'West', 2500.00, NULL),
(5, 'Karan', 'Clothing', 6000.00, 4, 2022, 'North', 500.00, NULL),
(6, 'Sneha', 'Furniture', 70000.00, 30, 2017, 'South', 5000.00, 'Promotion Eligible'),
(7, 'Vikas', 'Electronics', 15000.00, 9, 2019, 'West', 500.00, NULL),
(8, 'Anjali', 'Clothing', 25000.00, 15, 2018, 'East', 2000.00, NULL);
