-- SQL Queries File
-- Created: February 9, 2026
-- Purpose: Multiple SQL queries for data engineering tasks

-- ========================================
-- Query 1: How to create new table structure based on existing table (only schema)
-- ========================================

-- Input: Existing table "employees"
/*
employees table:
+----+--------+------------+--------+
| id | name   | department | salary |
+----+--------+------------+--------+
| 1  | John   | IT         | 75000  |
| 2  | Sarah  | HR         | 65000  |
| 3  | Mike   | Finance    | 80000  |
+----+--------+------------+--------+
*/

-- Query:
CREATE TABLE employees_backup AS
SELECT * FROM employees
WHERE 1=0;

-- or
SELECT * INTO employees_backup
FROM employees
WHERE 1=0;

-- Alternative syntax (some databases):
-- CREATE TABLE employees_backup LIKE employees;

-- Output: New table "employees_backup" created with same structure but no data
/*
employees_backup table:
+----+------+------------+--------+
| id | name | department | salary |
+----+------+------------+--------+
(Empty table with same schema)
*/


-- ========================================
-- Query 2: How to create new table structure based on existing table (with data)
-- ========================================

-- Input: Existing table "employees"
/*
employees table:
+----+--------+------------+--------+
| id | name   | department | salary |
+----+--------+------------+--------+
| 1  | John   | IT         | 75000  |
| 2  | Sarah  | HR         | 65000  |
| 3  | Mike   | Finance    | 80000  |
+----+--------+------------+--------+
*/

-- Query:
CREATE TABLE employees_copy AS
SELECT * FROM employees;

-- or
SELECT * INTO employees_copy
FROM employees
WHERE 1=1;

-- Or to copy only specific department:
CREATE TABLE it_employees AS
SELECT * FROM employees
WHERE department = 'IT';

-- Output: New table "employees_copy" created with same structure and all data
/*
employees_copy table:
+----+--------+------------+--------+
| id | name   | department | salary |
+----+--------+------------+--------+
| 1  | John   | IT         | 75000  |
| 2  | Sarah  | HR         | 65000  |
| 3  | Mike   | Finance    | 80000  |
+----+--------+------------+--------+
*/


-- ========================================
-- Query 3: How to find if duplicated records are there in table or not
-- ========================================

-- Input: Table "orders" with potential duplicates
/*
orders table:
+----------+------------+---------+
| order_id | product_id | amount  |
+----------+------------+---------+
| 1        | 101        | 250.00  |
| 2        | 102        | 150.00  |
| 3        | 101        | 250.00  |
| 4        | 103        | 300.00  |
| 5        | 102        | 150.00  |
+----------+------------+---------+
*/

-- Query:
SELECT 
    CASE 
        WHEN COUNT(*) > COUNT(DISTINCT product_id, amount) 
        THEN 'Duplicates Exist' 
        ELSE 'No Duplicates' 
    END AS duplicate_status
FROM orders;

-- Alternative: Get duplicate count
SELECT 
    product_id, 
    amount, 
    COUNT(*) as duplicate_count
FROM orders
GROUP BY product_id, amount
HAVING COUNT(*) > 1;

-- Output:
/*
Result 1:
+-------------------+
| duplicate_status  |
+-------------------+
| Duplicates Exist  |
+-------------------+

Result 2 (specific duplicates):
+------------+---------+-----------------+
| product_id | amount  | duplicate_count |
+------------+---------+-----------------+
| 101        | 250.00  | 2               |
| 102        | 150.00  | 2               |
+------------+---------+-----------------+
*/


-- ========================================
-- Query 4: Find duplicated records which repeated multiple times in a table
-- ========================================

-- Input: Table "customer_orders"
/*
customer_orders table:
+----+-------------+------------+---------+
| id | customer_id | product    | price   |
+----+-------------+------------+---------+
| 1  | 100         | Laptop     | 1200.00 |
| 2  | 101         | Mouse      | 25.00   |
| 3  | 100         | Laptop     | 1200.00 |
| 4  | 102         | Keyboard   | 75.00   |
| 5  | 100         | Laptop     | 1200.00 |
| 6  | 101         | Mouse      | 25.00   |
| 7  | 103         | Monitor    | 350.00  |
+----+-------------+------------+---------+
*/

-- Query:
SELECT 
    customer_id, 
    product, 
    price,
    COUNT(*) as occurrence_count
FROM customer_orders
GROUP BY customer_id, product, price
HAVING COUNT(*) > 1
ORDER BY occurrence_count DESC;

-- With all original row details:
SELECT co.*
FROM customer_orders co
INNER JOIN (
    SELECT customer_id, product, price
    FROM customer_orders
    GROUP BY customer_id, product, price
    HAVING COUNT(*) > 1
) dup ON co.customer_id = dup.customer_id 
    AND co.product = dup.product 
    AND co.price = dup.price
ORDER BY co.customer_id, co.product;

-- Output:
/*
Result 1 (Summary):
+-------------+---------+---------+------------------+
| customer_id | product | price   | occurrence_count |
+-------------+---------+---------+------------------+
| 100         | Laptop  | 1200.00 | 3                |
| 101         | Mouse   | 25.00   | 2                |
+-------------+---------+---------+------------------+

Result 2 (All duplicate rows):
+----+-------------+------------+---------+
| id | customer_id | product    | price   |
+----+-------------+------------+---------+
| 1  | 100         | Laptop     | 1200.00 |
| 3  | 100         | Laptop     | 1200.00 |
| 5  | 100         | Laptop     | 1200.00 |
| 2  | 101         | Mouse      | 25.00   |
| 6  | 101         | Mouse      | 25.00   |
+----+-------------+------------+---------+
*/


-- ========================================
-- Query 5: How to remove duplicates from a table
-- ========================================

-- Input: Table "products" with duplicates
/*
products table:
+----+-------------+----------+---------+
| id | product_name| category | price   |
+----+-------------+----------+---------+
| 1  | Widget A    | Tools    | 50.00   |
| 2  | Gadget B    | Electronics | 120.00 |
| 3  | Widget A    | Tools    | 50.00   |
| 4  | Tool C      | Hardware | 35.00   |
| 5  | Gadget B    | Electronics | 120.00 |
| 6  | Widget A    | Tools    | 50.00   |
+----+-------------+----------+---------+
*/

-- Method 1: Using ROW_NUMBER() - Keep first occurrence
WITH CTE AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY product_name, category, price 
            ORDER BY id
        ) as row_num
    FROM products
)
DELETE FROM products
WHERE id IN (
    SELECT id FROM CTE WHERE row_num > 1
);

-- Method 2: Using temporary table
CREATE TABLE products_temp AS
SELECT DISTINCT product_name, category, price
FROM products;

DELETE FROM products;

INSERT INTO products (product_name, category, price)
SELECT product_name, category, price
FROM products_temp;

DROP TABLE products_temp;

-- Method 3: Self JOIN to delete duplicates (keeping lowest id)
DELETE FROM products
WHERE id NOT IN (
    SELECT MIN(id)
    FROM products
    GROUP BY product_name, category, price
);

-- Output: Table "products" after removing duplicates
/*
products table (after cleanup):
+----+-------------+-------------+---------+
| id | product_name| category    | price   |
+----+-------------+-------------+---------+
| 1  | Widget A    | Tools       | 50.00   |
| 2  | Gadget B    | Electronics | 120.00  |
| 4  | Tool C      | Hardware    | 35.00   |
+----+-------------+-------------+---------+
(Duplicates removed, keeping first occurrence of each unique combination)
*/

