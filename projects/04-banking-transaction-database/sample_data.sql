-- =============================================================================
-- Project 04: Banking and Transaction Management - Sample Data
-- =============================================================================

USE proj04_banking_ledger;

INSERT INTO customer (customer_id, customer_name, city, kyc_status) VALUES
(1, 'Amit Shah', 'Ahmedabad', 'Verified'),
(2, 'Neha Patel', 'Mumbai', 'Pending'),
(3, 'Rahul Mehta', 'Delhi', 'Verified'),
(4, 'Sneha Kapoor', 'Delhi', 'Verified'),
(5, 'Vikas Singh', 'Bangalore', 'Pending'),
(6, 'Pooja Sharma', 'Pune', 'Verified'),
(7, 'Arjun Reddy', 'Hyderabad', 'Verified'),
(8, 'Kiran Patel', 'Ahmedabad', 'Pending'),
(9, 'Anjali Verma', 'Delhi', 'Verified'),
(10, 'Rohit Jain', 'Jaipur', 'Pending');

INSERT INTO accounts (account_id, customer_id, account_type, balance) VALUES
(101, 1, 'Savings', 15000.00),
(102, 2, 'Current', 8000.00),
(103, 3, 'Savings', 20000.00),
(104, 4, 'Savings', 5000.00),
(105, 5, 'Current', 12000.00),
(106, 6, 'Savings', 3000.00),
(107, 7, 'Savings', 7000.00),
(108, 8, 'Current', 4000.00);

-- Raw merchants dump (missing merchant_id = 204; Zomato has ID 9)
INSERT INTO merchants_raw_staging (merchant_id, merchant_name) VALUES
(9, 'Zomato'), (201, 'Amazon'), (202, 'Flipkart'), (203, 'Swiggy'), (205, 'Uber'), (206, 'Netflix');

INSERT INTO transactions_raw_staging VALUES
(301, 101, 201, 6000.00, 'Debit', 'Success', '2024-01-10'),
(302, 102, 202, 2000.00, 'Debit', 'Failed', '2024-01-11'),
(303, 103, 203, 7000.00, 'Debit', 'Success', '2024-01-12'),
(304, 104, 204, 3000.00, 'Debit', 'Failed', '2024-01-13'),
(305, 105, 205, 8000.00, 'Debit', 'Success', '2024-01-14'),
(306, 106, 206, 1000.00, 'Debit', 'Success', '2024-01-15'),
(307, 107, 201, 4500.00, 'Debit', 'Failed', '2024-01-16'),
(308, 108, 202, 2500.00, 'Debit', 'Success', '2024-01-17'),
(309, 101, 203, 9000.00, 'Debit', 'Failed', '2024-01-18'),
(310, 103, 204, 1500.00, 'Debit', 'Success', '2024-01-19');

-- Reconciled production merchants table (registers 204 as reconciled Zomato/Unmapped ID)
INSERT INTO merchants (merchant_id, merchant_name, is_reconciled_placeholder) VALUES
(9, 'Zomato (Legacy ID 9)', 0),
(201, 'Amazon', 0),
(202, 'Flipkart', 0),
(203, 'Swiggy', 0),
(204, 'Unregistered Merchant 204 (Reconciled)', 1),
(205, 'Uber', 0),
(206, 'Netflix', 0);

INSERT INTO transactions
SELECT * FROM transactions_raw_staging;  -- noqa: AM04
