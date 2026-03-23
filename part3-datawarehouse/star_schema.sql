-- ============================================================
-- Part 3.1 — Star Schema Design (Data Warehouse)
-- Dataset: retail_transactions.csv
-- ETL Issues Fixed:
--   1. Date formats normalised to YYYY-MM-DD
--   2. NULL/empty store_city values replaced with 'Unknown'
--   3. Category casing standardised (electronics → Electronics, Grocery → Groceries)
-- ============================================================

-- --------------------------------------------------------
-- Dimension Table 1: dim_date
-- --------------------------------------------------------
CREATE TABLE dim_date (
    date_id     INT          PRIMARY KEY,
    full_date   DATE         NOT NULL,
    year        INT          NOT NULL,
    month       INT          NOT NULL,
    month_name  VARCHAR(20)  NOT NULL,
    quarter     INT          NOT NULL
);

-- --------------------------------------------------------
-- Dimension Table 2: dim_store
-- --------------------------------------------------------
CREATE TABLE dim_store (
    store_id    INT          PRIMARY KEY,
    store_name  VARCHAR(100) NOT NULL,
    city        VARCHAR(100) NOT NULL
);

-- --------------------------------------------------------
-- Dimension Table 3: dim_product
-- --------------------------------------------------------
CREATE TABLE dim_product (
    product_id    INT          PRIMARY KEY,
    product_name  VARCHAR(100) NOT NULL,
    category      VARCHAR(50)  NOT NULL
);

-- --------------------------------------------------------
-- Fact Table: fact_sales
-- --------------------------------------------------------
CREATE TABLE fact_sales (
    sale_id        INT            PRIMARY KEY,
    date_id        INT            NOT NULL,
    store_id       INT            NOT NULL,
    product_id     INT            NOT NULL,
    transaction_id VARCHAR(10)    NOT NULL,
    units_sold     INT            NOT NULL,
    unit_price     DECIMAL(12,2)  NOT NULL,
    total_revenue  DECIMAL(14,2)  NOT NULL,
    FOREIGN KEY (date_id)    REFERENCES dim_date(date_id),
    FOREIGN KEY (store_id)   REFERENCES dim_store(store_id),
    FOREIGN KEY (product_id) REFERENCES dim_product(product_id)
);

-- ============================================================
-- INSERT: dim_date  (one row per unique date used below)
-- ============================================================
INSERT INTO dim_date (date_id, full_date, year, month, month_name, quarter) VALUES
(1,  '2023-01-15', 2023, 1,  'January',  1),
(2,  '2023-02-05', 2023, 2,  'February', 1),
(3,  '2023-03-31', 2023, 3,  'March',    1),
(4,  '2023-04-14', 2023, 4,  'April',    2),
(5,  '2023-05-21', 2023, 5,  'May',      2),
(6,  '2023-06-04', 2023, 6,  'June',     2),
(7,  '2023-07-22', 2023, 7,  'July',     3),
(8,  '2023-08-09', 2023, 8,  'August',   3),
(9,  '2023-09-17', 2023, 9,  'September',3),
(10, '2023-10-26', 2023, 10, 'October',  4),
(11, '2023-11-18', 2023, 11, 'November', 4),
(12, '2023-12-08', 2023, 12, 'December', 4);

-- ============================================================
-- INSERT: dim_store
-- ============================================================
INSERT INTO dim_store (store_id, store_name, city) VALUES
(1, 'Chennai Anna',    'Chennai'),
(2, 'Mumbai Central',  'Mumbai'),
(3, 'Bangalore MG',    'Bangalore'),
(4, 'Delhi South',     'Delhi'),
(5, 'Pune FC Road',    'Pune');

-- ============================================================
-- INSERT: dim_product  (cleaned categories)
-- ============================================================
INSERT INTO dim_product (product_id, product_name, category) VALUES
(1,  'Smartwatch',  'Electronics'),
(2,  'Tablet',      'Electronics'),
(3,  'Phone',       'Electronics'),
(4,  'Speaker',     'Electronics'),
(5,  'Headphones',  'Electronics'),
(6,  'Laptop',      'Electronics'),
(7,  'Jeans',       'Clothing'),
(8,  'Jacket',      'Clothing'),
(9,  'Saree',       'Clothing'),
(10, 'T-Shirt',     'Clothing'),
(11, 'Atta 10kg',   'Groceries'),
(12, 'Biscuits',    'Groceries'),
(13, 'Milk 1L',     'Groceries'),
(14, 'Pulses 1kg',  'Groceries'),
(15, 'Rice 5kg',    'Groceries');

-- ============================================================
-- INSERT: fact_sales  (12 rows — one per distinct date above)
-- Source: retail_transactions.csv with ETL cleaning applied
-- ============================================================
INSERT INTO fact_sales (sale_id, date_id, store_id, product_id, transaction_id, units_sold, unit_price, total_revenue) VALUES
(1,  1,  1, 1,  'TXN5004', 10, 58851.01, 588510.10),   -- Smartwatch, Chennai Anna, Jan
(2,  2,  1, 3,  'TXN5002', 20, 48703.39, 974067.80),   -- Phone, Chennai Anna, Feb
(3,  3,  5, 4,  'TXN5197', 12, 49262.78, 591153.36),   -- Speaker, Pune FC Road, Mar
(4,  4,  1, 3,  'TXN5106', 10, 48703.39, 487033.90),   -- Phone, Chennai Anna, Apr
(5,  5,  3, 6,  'TXN5012', 13, 42343.15, 550460.95),   -- Laptop, Bangalore MG, May
(6,  6,  2, 3,  'TXN5072', 12, 48703.39, 584440.68),   -- Phone, Mumbai Central, Jun
(7,  7,  1, 15, 'TXN5207', 14, 52195.05, 730730.70),   -- Rice 5kg, Chennai Anna, Jul
(8,  8,  3, 1,  'TXN5009', 3,  58851.01, 176553.03),   -- Smartwatch, Bangalore MG, Aug
(9,  9,  3, 6,  'TXN5193', 13, 42343.15, 550460.95),   -- Laptop, Bangalore MG, Sep
(10, 10, 5, 7,  'TXN5007', 16, 2317.47,  37079.52),    -- Jeans, Pune FC Road, Oct
(11, 11, 4, 8,  'TXN5014', 5,  30187.24, 150936.20),   -- Jacket, Delhi South, Nov
(12, 12, 3, 12, 'TXN5008', 9,  27469.99, 247229.91);   -- Biscuits, Bangalore MG, Dec
