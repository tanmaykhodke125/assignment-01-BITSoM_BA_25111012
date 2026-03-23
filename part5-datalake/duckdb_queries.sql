-- ============================================================
-- Part 5.1 — Data Lake Cross-Format Queries using DuckDB
--
-- All queries read DIRECTLY from raw files (no pre-loading).
-- File paths are relative — run DuckDB from the project root:
--   duckdb  (then copy-paste queries below)
-- OR adjust paths to absolute if needed.
--
-- File schemas used:
--   customers.csv    → customer_id, name, city, signup_date, email
--   orders.json      → order_id, customer_id, order_date, status,
--                       total_amount, num_items
--   products.parquet → product_id, name, category, price, order_id
-- ============================================================

-- Q1: List all customers along with the total number of orders they have placed
SELECT
    c.customer_id,
    c.name                   AS customer_name,
    COUNT(o.order_id)        AS total_orders
FROM read_csv_auto('datasets/customers.csv') c
LEFT JOIN read_json_auto('datasets/orders.json') o
       ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name
ORDER BY total_orders DESC;

-- Q2: Find the top 3 customers by total order value
SELECT
    c.customer_id,
    c.name                   AS customer_name,
    SUM(o.total_amount)      AS total_order_value
FROM read_csv_auto('datasets/customers.csv') c
JOIN read_json_auto('datasets/orders.json') o
  ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name
ORDER BY total_order_value DESC
LIMIT 3;

-- Q3: List all products purchased by customers from Bangalore
SELECT DISTINCT
    p.name                   AS product_name,
    p.category,
    c.name                   AS customer_name,
    c.city
FROM read_csv_auto('datasets/customers.csv') c
JOIN read_json_auto('datasets/orders.json') o
  ON c.customer_id = o.customer_id
JOIN read_parquet('datasets/products.parquet') p
  ON p.order_id = o.order_id
WHERE LOWER(c.city) = 'bangalore'
ORDER BY p.name;

-- Q4: Join all three files — customer name, order date, product name, quantity
SELECT
    c.name                   AS customer_name,
    o.order_date,
    p.name                   AS product_name,
    o.num_items              AS quantity
FROM read_csv_auto('datasets/customers.csv') c
JOIN read_json_auto('datasets/orders.json') o
  ON c.customer_id = o.customer_id
JOIN read_parquet('datasets/products.parquet') p
  ON p.order_id = o.order_id
ORDER BY o.order_date, c.name;
