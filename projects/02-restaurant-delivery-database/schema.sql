-- =============================================================================
-- Project 02: Restaurant and Food Delivery Database - Production Schema
-- Target: MySQL 8.0.44+ (InnoDB, utf8mb4_0900_ai_ci)
-- Upgrades raw a02_*.sql dumps with explicit FOREIGN KEY and CHECK constraints
-- =============================================================================

CREATE DATABASE IF NOT EXISTS proj02_restaurant_delivery
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE proj02_restaurant_delivery;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS menu_items;
DROP TABLE IF EXISTS delivery_partners;
DROP TABLE IF EXISTS restaurants;
DROP TABLE IF EXISTS customers;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Customers Table (with self-referencing referral_id FOREIGN KEY)
CREATE TABLE customers (
    customer_id INT NOT NULL,
    name VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,
    phone VARCHAR(15) DEFAULT NULL,
    signup_date DATE DEFAULT NULL,
    referral_id INT DEFAULT NULL,
    PRIMARY KEY (customer_id),
    CONSTRAINT fk_customers_referral
        FOREIGN KEY (referral_id) REFERENCES customers (customer_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 2. Restaurants Table
CREATE TABLE restaurants (
    restaurant_id INT NOT NULL,
    name VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,
    rating DECIMAL(2, 1) DEFAULT NULL,
    cuisine VARCHAR(50) NOT NULL,
    opening_date DATE DEFAULT NULL,
    PRIMARY KEY (restaurant_id),
    CONSTRAINT chk_restaurants_rating CHECK (rating IS NULL OR (rating >= 0.0 AND rating <= 5.0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 3. Menu Items Table
CREATE TABLE menu_items (
    item_id INT NOT NULL,
    restaurant_id INT NOT NULL,
    item_name VARCHAR(50) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    category VARCHAR(50) NOT NULL,
    availability VARCHAR(10) DEFAULT NULL,
    PRIMARY KEY (item_id),
    CONSTRAINT chk_menu_items_price CHECK (price > 0),
    CONSTRAINT fk_menu_items_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES restaurants (restaurant_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 4. Delivery Partners Table
CREATE TABLE delivery_partners (
    partner_id INT NOT NULL,
    name VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,
    rating DECIMAL(2, 1) DEFAULT NULL,
    joining_date DATE DEFAULT NULL,
    vehicle_type VARCHAR(20) NOT NULL,
    PRIMARY KEY (partner_id),
    CONSTRAINT chk_partners_rating CHECK (rating IS NULL OR (rating >= 0.0 AND rating <= 5.0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 5. Orders Table
CREATE TABLE orders (
    order_id INT NOT NULL,
    customer_id INT NOT NULL,
    restaurant_id INT NOT NULL,
    order_date DATE DEFAULT NULL,
    total_amount DECIMAL(10, 2) DEFAULT NULL,
    delivery_partner_id INT DEFAULT NULL,
    PRIMARY KEY (order_id),
    CONSTRAINT chk_orders_total_nonneg CHECK (total_amount IS NULL OR total_amount >= 0),
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_orders_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES restaurants (restaurant_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_orders_delivery_partner
        FOREIGN KEY (delivery_partner_id) REFERENCES delivery_partners (partner_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 6. Order Items Junction Table
CREATE TABLE order_items (
    order_item_id INT NOT NULL,
    order_id INT NOT NULL,
    item_id INT NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    discount DECIMAL(10, 2) DEFAULT NULL,
    PRIMARY KEY (order_item_id),
    CONSTRAINT chk_order_items_qty CHECK (quantity > 0),
    CONSTRAINT chk_order_items_price CHECK (price >= 0),
    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id) REFERENCES orders (order_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_order_items_menu_item
        FOREIGN KEY (item_id) REFERENCES menu_items (item_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
