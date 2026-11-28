-- Module 06: Constraints and Keys - Practical Examples from Archive Schemas
-- Target: MySQL 8.0+

CREATE DATABASE IF NOT EXISTS mod06_constraints;
USE mod06_constraints;

-- 1. Customers table with PRIMARY KEY, NOT NULL, UNIQUE candidate key (email), and DEFAULT
CREATE TABLE customers (
    customer_id INT NOT NULL AUTO_INCREMENT,
    customer_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL DEFAULT 'Surat',
    PRIMARY KEY (customer_id),
    UNIQUE KEY uq_customers_email (email)
) ENGINE=InnoDB;

-- 2. Products table with CHECK constraint (inspired by a01_sales.sql CHECK (amount > 0))
CREATE TABLE products (
    product_id INT NOT NULL,
    product_name VARCHAR(50) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    in_stock INT NOT NULL DEFAULT 0,
    PRIMARY KEY (product_id),
    CONSTRAINT chk_products_price_positive CHECK (price > 0),
    CONSTRAINT chk_products_stock_nonneg CHECK (in_stock >= 0)
) ENGINE=InnoDB;

-- 3. Orders table with FOREIGN KEY (ON DELETE CASCADE ON UPDATE CASCADE from a05_orders.sql)
CREATE TABLE orders (
    order_id INT NOT NULL,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    PRIMARY KEY (order_id),
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 4. Order Items junction table demonstrating a COMPOSITE PRIMARY KEY (order_id, product_id)
CREATE TABLE order_items (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    PRIMARY KEY (order_id, product_id),
    CONSTRAINT chk_order_items_qty CHECK (quantity > 0),
    CONSTRAINT fk_oi_order
        FOREIGN KEY (order_id) REFERENCES orders (order_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_oi_product
        FOREIGN KEY (product_id) REFERENCES products (product_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

INSERT INTO customers (customer_id, customer_name, email, city) VALUES
(1, 'Amit', 'amit@example.com', 'Surat'),
(2, 'Riya', 'riya@example.com', 'Mumbai');

INSERT INTO products (product_id, product_name, price, in_stock) VALUES
(201, 'Laptop', 50000.00, 10),
(203, 'Shoes', 3000.00, 35);

INSERT INTO orders (order_id, customer_id, order_date) VALUES
(101, 1, '2026-04-01');

INSERT INTO order_items (order_id, product_id, quantity) VALUES
(101, 201, 1),
(101, 203, 2);

SELECT
    o.order_id,
    c.customer_name,
    p.product_name,
    oi.quantity,
    p.price,
    (oi.quantity * p.price) AS line_total
FROM order_items oi
INNER JOIN orders o ON oi.order_id = o.order_id
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN products p ON oi.product_id = p.product_id;

DROP DATABASE mod06_constraints;
