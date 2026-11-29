-- =============================================================================
-- Project 03: E-Commerce Order and Delivery Management - Sample Data
-- =============================================================================

USE proj03_ecommerce_orders;

INSERT INTO customers (customer_id, name, phone, city) VALUES
(1, 'Amit', '9876543210', 'Surat'),
(2, 'Riya', '9876543211', 'Mumbai'),
(3, 'Rahul', NULL, 'Delhi'),
(4, 'Sneha', '9876543213', 'Surat'),
(6, 'Karan', '9876543215', 'Pune'),
(7, 'Neha', NULL, 'Mumbai'),
(8, 'Vikas', '9876543217', 'Delhi'),
(9, 'Priya', '9876543218', 'Surat'),
(10, 'Ankit', '9876543219', 'Pune'),
(11, 'Pooja', NULL, 'Mumbai'),
(12, 'Rohit', '9876543221', 'Delhi'),
(13, 'Meena', '9876543222', 'Surat'),
(14, 'Deepak', NULL, 'Pune');

INSERT INTO products (product_id, product_name, unit_price, is_active) VALUES
(1, 'Pizza', 250.00, 1),
(2, 'Burger', 150.00, 1),
(3, 'Pasta', 200.00, 1),
(4, 'Sandwich', 120.00, 1),
(5, 'Fries', 100.00, 1);

INSERT INTO delivery_partners (partner_id, name, rating) VALUES
(1, 'Raj', 4.5), (2, 'Aman', 4.2), (3, 'Vijay', NULL), (4, 'Suresh', 4.8), (5, 'Raj', 4.5),
(6, 'Deepak', 4.1), (7, 'Kunal', 3.9), (8, 'Manoj', 4.3), (9, 'Ravi', 4.0), (10, 'Arun', 4.6),
(11, 'Aman', 4.2), (12, 'Sunil', 3.8), (13, 'Ramesh', 4.4), (14, 'Ajay', 4.7), (15, 'Nikhil', NULL);

INSERT INTO orders (order_id, customer_id, platform, order_date, status) VALUES
(101, 1, 'Zomato', '2026-04-01', 'Delivered'),
(102, 2, 'Swiggy', '2026-04-02', 'Pending'),
(103, 3, 'Zomato', '2026-04-02', 'Cancelled'),
(104, 4, 'Swiggy', '2026-04-03', 'Delivered'),
(106, 6, 'Swiggy', '2026-04-04', 'Pending'),
(107, 7, 'Zomato', '2026-04-05', 'Pending'),
(108, 8, 'Swiggy', '2026-04-05', 'Delivered'),
(109, 9, 'Zomato', '2026-04-06', 'Delivered'),
(110, 10, 'Swiggy', '2026-04-06', 'Cancelled'),
(111, 11, 'Zomato', '2026-04-07', 'Delivered'),
(112, 12, 'Swiggy', '2026-04-07', 'Pending'),
(113, 13, 'Zomato', '2026-04-08', 'Delivered'),
(114, 14, 'Swiggy', '2026-04-08', 'Delivered');

INSERT INTO order_items (item_id, order_id, product_id, product_name, price, quantity) VALUES
(1, 101, 1, 'Pizza', 250.00, 2),
(2, 102, 2, 'Burger', 150.00, 1),
(3, 103, 3, 'Pasta', 200.00, 1),
(4, 104, 1, 'Pizza', 250.00, 2),
(6, 106, 2, 'Burger', 150.00, 2),
(7, 107, 1, 'Pizza', 250.00, 1),
(8, 108, 3, 'Pasta', 200.00, 2),
(9, 109, 1, 'Pizza', 250.00, 2),
(10, 110, 2, 'Burger', 150.00, 1),
(11, 111, 4, 'Sandwich', 120.00, 2),
(12, 112, 1, 'Pizza', 250.00, 1),
(13, 113, 3, 'Pasta', 200.00, 1),
(14, 114, 2, 'Burger', 150.00, 3);

INSERT INTO deliveries (delivery_id, order_id, partner_id, delivery_status) VALUES
(1, 101, 1, 'Delivered'),
(2, 102, 4, 'Pending'),
(3, 103, 3, 'Cancelled'),
(4, 104, 4, 'Delivered'),
(6, 106, 4, 'Pending'),
(7, 107, 7, 'Pending'),
(8, 108, 8, 'Delivered'),
(9, 109, 9, 'Delivered'),
(10, 110, 10, 'Cancelled'),
(11, 111, 11, 'Delivered'),
(12, 112, 12, 'Pending'),
(13, 113, 13, 'Delivered'),
(14, 114, 14, 'Delivered');

INSERT INTO a03_customers_staging VALUES
(1, 'Amit', 'Mumbai', '9876543210'), (2, 'Neha', 'Delhi', '9876543211'),
(3, 'Raj', 'Pune', '9876543212'), (4, 'Priya', 'Ahmedabad', '9876543213'),
(5, 'Karan', 'Jaipur', '9876543214'), (6, 'Simran', 'Delhi', '9876543215'),
(7, 'Rohit', 'Mumbai', '9876543216'), (8, 'Anjali', 'Surat', '9876543217');

INSERT INTO a03_orders_staging VALUES
(101, '2024-01-10', 5000.00, 1), (102, '2024-01-12', 7000.00, 2),
(103, '2024-01-15', 3000.00, 2), (104, '2024-01-18', 9000.00, 4),
(105, '2024-01-20', 2000.00, NULL), (106, '2024-01-22', 8500.00, 6),
(107, '2024-01-25', 4000.00, NULL), (108, '2024-01-28', 6500.00, 3);

INSERT INTO a06_orders_staging VALUES
(101, 1, 'Zomato', '2026-04-01', 'Delivered'), (102, 2, 'Swiggy', '2026-04-02', 'Pending'),
(103, 3, 'Zomato', '2026-04-02', 'Cancelled'), (104, 4, 'Swiggy', '2026-04-03', 'Delivered'),
(105, 5, 'Zomato', '2026-04-03', 'Delivered'), (106, 6, 'Swiggy', '2026-04-04', NULL),
(107, 7, 'Zomato', '2026-04-05', 'Pending'), (108, 8, 'Swiggy', '2026-04-05', 'Delivered'),
(109, 9, 'Zomato', '2026-04-06', 'Delivered'), (110, 10, 'Swiggy', '2026-04-06', 'Cancelled'),
(111, 11, 'Zomato', '2026-04-07', 'Delivered'), (112, 12, 'Swiggy', '2026-04-07', 'Pending'),
(113, 13, 'Zomato', '2026-04-08', 'Delivered'), (114, 14, 'Swiggy', '2026-04-08', 'Delivered'),
(115, 15, 'Zomato', '2026-04-09', 'Delivered'), (116, 1, 'Swiggy', '2026-04-09', 'Delivered');

INSERT INTO a06_deliveries_staging VALUES
(1, 101, 1, 'Delivered'), (2, 102, 2, 'Pending'), (3, 103, 3, 'Cancelled'), (4, 104, 4, 'Delivered'),
(5, 105, 5, 'Delivered'), (6, 106, 4, 'Pending'), (7, 107, 7, 'Pending'), (8, 108, 8, 'Delivered'),
(9, 109, 9, 'Delivered'), (10, 110, 10, 'Delivered'), (11, 111, 11, 'Delivered'), (12, 112, 12, 'Pending'),
(13, 113, 13, 'Delivered'), (14, 114, 14, 'Delivered'), (15, 115, 15, 'Pending'), (16, 116, 1, 'Delivered');
