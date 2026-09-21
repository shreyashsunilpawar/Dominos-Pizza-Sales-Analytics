/* =====================================================
   DATABASE: Domino's Ordering System
   DESCRIPTION: Schema for managing customers, orders,
                pizzas, and order details
   ===================================================== */
   
CREATE DATABASE dominos_db;
USE dominos_db;
-- =====================================================
-- TABLE: customers
-- Stores customer personal and contact information
-- =====================================================

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    phone_number BIGINT,
    address TEXT,
    city VARCHAR(50),
    state VARCHAR(50),
    postal_code VARCHAR(20)
);

-- =====================================================
-- TABLE: pizza_types
-- Stores pizza category and ingredients
-- =====================================================
CREATE TABLE pizza_types (
    pizza_type_id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100),
    category VARCHAR(50),
    ingredients TEXT
);

-- =====================================================
-- TABLE: pizzas
-- Stores pizza size and pricing
-- =====================================================
CREATE TABLE pizzas (
    pizza_id VARCHAR(50) PRIMARY KEY,
    pizza_type_id VARCHAR(50),
    size VARCHAR(10),
    price DECIMAL(10,2),
    FOREIGN KEY (pizza_type_id) REFERENCES pizza_types(pizza_type_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- =====================================================
-- TABLE: orders
-- Stores order details placed by customers
-- =====================================================
CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    order_date DATE,
    order_time TIME,
    customer_id INT,
    status VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- =====================================================
-- TABLE: order_details
-- Stores items within each order
-- =====================================================
CREATE TABLE order_details (
    order_details_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    pizza_id VARCHAR(50),
    quantity INT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (pizza_id) REFERENCES pizzas(pizza_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- 1. Add foreign key to orders table
ALTER TABLE orders
ADD CONSTRAINT fk_customer
FOREIGN KEY (customer_id)
REFERENCES customers(customer_id)
ON DELETE CASCADE
ON UPDATE CASCADE;

-- 2. Add foreign keys to order_details table
ALTER TABLE order_details
ADD CONSTRAINT fk_order
FOREIGN KEY (order_id)
REFERENCES orders(order_id)
ON DELETE CASCADE
ON UPDATE CASCADE;

ALTER TABLE order_details
ADD CONSTRAINT fk_pizza
FOREIGN KEY (pizza_id)
REFERENCES pizzas(pizza_id)
ON DELETE CASCADE
ON UPDATE CASCADE;

-- 3. Add foreign key to pizzas table
ALTER TABLE pizzas
ADD CONSTRAINT fk_pizza_type
FOREIGN KEY (pizza_type_id)
REFERENCES pizza_types(pizza_type_id)
ON DELETE CASCADE
ON UPDATE CASCADE;

