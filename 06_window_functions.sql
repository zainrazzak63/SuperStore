use superstore;

SELECT 
    p.category,
    p.sub_category,
    p.product_name,
    ROUND(SUM(oi.profit), 2) AS total_profit,
    RANK() OVER (PARTITION BY p.category ORDER BY SUM(oi.profit) DESC) AS profit_rank_in_category
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category, p.sub_category, p.product_name;



WITH RankedProducts AS (
    SELECT 
        p.category,
        p.product_name,
        ROUND(SUM(oi.sales), 2) AS total_sales,
        ROUND(SUM(oi.profit), 2) AS total_profit,
        DENSE_RANK() OVER (PARTITION BY p.category ORDER BY SUM(oi.profit) DESC) as rnk
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY p.category, p.product_name
)
SELECT category, product_name, total_sales, total_profit, rnk
FROM RankedProducts
WHERE rnk <= 3;


WITH MonthlySales AS (
    SELECT 
        DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
        SUM(oi.sales) AS monthly_sales
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    GROUP BY order_month
)
SELECT 
    order_month,
    ROUND(monthly_sales, 2) AS monthly_sales,
    ROUND(SUM(monthly_sales) OVER (ORDER BY order_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS running_total_sales
FROM MonthlySales;



WITH MonthlySales AS (
    SELECT 
        DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
        SUM(oi.sales) AS monthly_sales
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    GROUP BY order_month
)
SELECT 
    order_month,
    ROUND(monthly_sales, 2) AS current_month_sales,
    ROUND(LAG(monthly_sales, 1) OVER (ORDER BY order_month), 2) AS previous_month_sales,
    ROUND(monthly_sales - LAG(monthly_sales, 1) OVER (ORDER BY order_month), 2) AS sales_diff,
    ROUND(((monthly_sales - LAG(monthly_sales, 1) OVER (ORDER BY order_month)) / LAG(monthly_sales, 1) OVER (ORDER BY order_month)) * 100, 2) AS mom_growth_pct
FROM MonthlySales;



WITH RegionCustomerSales AS (
    SELECT 
        o.region,
        c.customer_id,
        c.customer_name,
        SUM(oi.sales) AS total_sales,
        ROW_NUMBER() OVER (PARTITION BY o.region ORDER BY SUM(oi.sales) DESC) AS rn
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    JOIN customers c ON o.customer_id = c.customer_id
    GROUP BY o.region, c.customer_id, c.customer_name
)
SELECT 
    region,
    customer_id,
    customer_name,
    ROUND(total_sales, 2) AS total_sales
FROM RegionCustomerSales
WHERE rn = 1;


SELECT 
    p.category,
    ROUND(SUM(oi.sales), 2) AS category_sales,
    ROUND(SUM(SUM(oi.sales)) OVER (), 2) AS grand_total_sales,
    ROUND((SUM(oi.sales) / SUM(SUM(oi.sales)) OVER ()) * 100, 2) AS percentage_share_of_total
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY category_sales DESC;


WITH MonthlySales AS (
    SELECT 
        DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
        SUM(oi.sales) AS monthly_sales
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    GROUP BY order_month
)
SELECT 
    order_month,
    ROUND(monthly_sales, 2) AS monthly_sales,
    ROUND(AVG(monthly_sales) OVER (ORDER BY order_month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg_3_months
FROM MonthlySales;