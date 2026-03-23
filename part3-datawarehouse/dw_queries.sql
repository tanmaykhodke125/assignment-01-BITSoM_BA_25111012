-- ============================================================
-- Part 3.2 — Analytical Queries (Data Warehouse)
-- All queries run against the star schema tables created in
-- star_schema.sql (fact_sales, dim_date, dim_store, dim_product)
-- ============================================================

-- Q1: Total sales revenue by product category for each month
SELECT
    d.year,
    d.month_name,
    p.category,
    SUM(f.total_revenue)  AS total_revenue
FROM fact_sales f
JOIN dim_date    d ON f.date_id    = d.date_id
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY d.year, d.month, d.month_name, p.category
ORDER BY d.year, d.month, p.category;

-- Q2: Top 2 performing stores by total revenue
SELECT
    s.store_name,
    s.city,
    SUM(f.total_revenue) AS total_revenue
FROM fact_sales f
JOIN dim_store s ON f.store_id = s.store_id
GROUP BY s.store_id, s.store_name, s.city
ORDER BY total_revenue DESC
LIMIT 2;

-- Q3: Month-over-month sales trend across all stores
-- Uses a self-join on dim_date to compare each month with the previous month
SELECT
    curr.year,
    curr.month_name,
    SUM(f_curr.total_revenue)                         AS current_month_revenue,
    SUM(f_prev.total_revenue)                         AS previous_month_revenue,
    ROUND(
        SUM(f_curr.total_revenue) - SUM(f_prev.total_revenue),
        2
    )                                                  AS revenue_change
FROM fact_sales   f_curr
JOIN dim_date     curr   ON f_curr.date_id = curr.date_id
LEFT JOIN dim_date prev  ON prev.year  = curr.year
                        AND prev.month = curr.month - 1
LEFT JOIN fact_sales f_prev ON f_prev.date_id = prev.date_id
GROUP BY curr.year, curr.month, curr.month_name
ORDER BY curr.year, curr.month;
