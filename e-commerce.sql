-- 1. Create the database
CREATE DATABASE IF NOT EXISTS ecommerce;

USE ecommerce;

-- 2. Create the tables

-- Table: customers
CREATE TABLE customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    address VARCHAR(255)
);

-- Table: products
CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    description TEXT
);

-- Table: orders
CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    product_id INT, 
    order_date DATE,
    total_amount DECIMAL(10, 2),
    FOREIGN KEY (customer_id) REFERENCES customers(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- 3. Insert Sample Data

-- Insert Customers
INSERT INTO customers (name, email, address) VALUES 
('Alice Johnson', 'alice@example.com', '123 Maple St'),
('Bob Smith', 'bob@example.com', '456 Oak Ave'),
('Charlie Brown', 'charlie@example.com', '789 Pine Rd'),
('Diana Prince', 'diana@example.com', '321 Elm St');

-- Insert Products
INSERT INTO products (name, price, description) VALUES 
('Product A', 100.00, 'High quality gadget'),
('Product B', 50.00, 'Standard widget'),
('Product C', 40.00, 'Budget tool'),
('Product D', 200.00, 'Premium device');

-- Insert Orders
-- Using CURRENT_DATE for some orders to ensure they appear in "Last 30 Days" query
INSERT INTO orders (customer_id, product_id, order_date, total_amount) VALUES 
(1, 1, CURRENT_DATE(), 100.00),
(1, 2, DATE_SUB(CURRENT_DATE(), INTERVAL 5 DAY), 50.00),
(2, 1, DATE_SUB(CURRENT_DATE(), INTERVAL 40 DAY), 100.00),
(3, 3, CURRENT_DATE(), 40.00),
(4, 4, CURRENT_DATE(), 200.00);

-- Retrieve all customers who have placed an order in the last 30 days.
SELECT DISTINCT c.name, c.email 
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE o.order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 30 DAY);

-- Get the total amount of all orders placed by each customer.
SELECT c.name, SUM(o.total_amount) as total_spent
FROM customers c
JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name;

-- Update the price of Product C to 45.00.
UPDATE products 
SET price = 45.00 
WHERE name = 'Product C';

-- Add a new column discount to the products table.
ALTER TABLE products 
ADD COLUMN discount DECIMAL(5, 2) DEFAULT 0.00;

-- Retrieve the top 3 products with the highest price.
SELECT name, price 
FROM products 
ORDER BY price DESC 
LIMIT 3;

--Get the names of customers who have ordered Product A.
SELECT DISTINCT c.name 
FROM customers c
JOIN orders o ON c.id = o.customer_id
JOIN products p ON o.product_id = p.id
WHERE p.name = 'Product A';

-- Join the orders and customers tables to retrieve the customer's name and order date for each order.
SELECT c.name, o.order_date, o.total_amount
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id;

-- Retrieve the orders with a total amount greater than 150.00.
SELECT * FROM orders 
WHERE total_amount > 150.00;

-- Normalize the database by creating a separate table for order items and updating the orders table.

-- Step A: Create the new order_items table
CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT DEFAULT 1,
    price_at_purchase DECIMAL(10, 2),
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- Step B: Migrate existing data from orders to order_items
INSERT INTO order_items (order_id, product_id, price_at_purchase)
SELECT id, product_id, total_amount FROM orders;

-- Step C: Remove the product_id from the orders table (as it is now in order_items)
ALTER TABLE orders DROP FOREIGN KEY orders_ibfk_2; -- Dropping the FK constraint first
ALTER TABLE orders DROP COLUMN product_id;

-- Retrieve the average total of all orders.
SELECT AVG(total_amount) as average_order_value 
FROM orders;