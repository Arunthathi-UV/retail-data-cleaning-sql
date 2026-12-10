SELECT
    invoice_month,
    COUNT(DISTINCT invoice_no) AS total_orders,
    SUM(quantity) AS total_units_sold,
    ROUND(SUM(revenue), 2) AS monthly_revenue
FROM retail_cleaned
GROUP BY invoice_month
ORDER BY invoice_month;
SELECT
    stock_code,
    MAX(description) AS product_description,
    SUM(quantity) AS total_units_sold,
    COUNT(DISTINCT invoice_no) AS order_appearances,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM retail_cleaned
GROUP BY stock_code
ORDER BY total_revenue DESC
LIMIT 10;
SELECT
    country,
    COUNT(DISTINCT customer_id) AS distinct_customers,
    COUNT(DISTINCT invoice_no) AS total_orders,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(SUM(revenue) * 100.0 / (SELECT SUM(revenue) FROM retail_cleaned), 2) AS revenue_share_pct
FROM retail_cleaned
GROUP BY country
ORDER BY total_revenue DESC
LIMIT 10;
WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(DISTINCT invoice_no) AS order_count,
        ROUND(SUM(revenue), 2) AS customer_revenue
    FROM retail_cleaned
    GROUP BY customer_id
)
SELECT
    CASE 
        WHEN order_count = 1 THEN 'One-Time Customer'
        ELSE 'Repeat Customer (2+ Orders)'
    END AS customer_type,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM customer_orders), 2) AS customer_pct,
    ROUND(SUM(customer_revenue), 2) AS total_revenue,
    ROUND(SUM(customer_revenue) * 100.0 / (SELECT SUM(customer_revenue) FROM customer_orders), 2) AS revenue_pct
FROM customer_orders
GROUP BY customer_type;
WITH monthly_sales AS (
    SELECT
        invoice_month,
        ROUND(SUM(revenue), 2) AS monthly_revenue
    FROM retail_cleaned
    GROUP BY invoice_month
)
SELECT
    invoice_month,
    monthly_revenue,
    LAG(monthly_revenue) OVER (ORDER BY invoice_month) AS prev_month_revenue,
    ROUND(
        (monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY invoice_month)) * 100.0
        / LAG(monthly_revenue) OVER (ORDER BY invoice_month),
        2
    ) AS mom_growth_pct,
    ROUND(SUM(monthly_revenue) OVER (ORDER BY invoice_month), 2) AS cumulative_revenue
FROM monthly_sales
ORDER BY invoice_month;


