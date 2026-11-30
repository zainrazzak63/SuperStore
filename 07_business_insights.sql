use superstore;

-- 1. Monthly Summary (Trend Analysis ke liye)
SELECT 
    DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
    YEAR(o.order_date) AS order_year,
    MONTH(o.order_date) AS order_month_num,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS total_customers,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit,
    ROUND((SUM(oi.profit) / SUM(oi.sales)) * 100, 2) AS profit_margin_pct
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
GROUP BY order_month, order_year, order_month_num
ORDER BY order_month ASC;



SELECT 
    p.category,
    p.sub_category,
    COUNT(DISTINCT oi.product_id) AS unique_products,
    COUNT(oi.row_id) AS total_items_sold,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit,
    ROUND((SUM(oi.profit) / SUM(oi.sales)) * 100, 2) AS profit_margin_pct
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category, p.sub_category
ORDER BY total_sales DESC;



-- 3. Discount vs Profit Summary (Pricing Strategy ke liye)
SELECT 
    CASE 
        WHEN oi.discount = 0 THEN '0% (No Discount)'
        WHEN oi.discount > 0 AND oi.discount <= 0.20 THEN '1% - 20%'
        WHEN oi.discount > 0.20 AND oi.discount <= 0.40 THEN '21% - 40%'
        ELSE 'Above 40%'
    END AS discount_slab,
    COUNT(oi.row_id) AS total_orders_count,
    ROUND(AVG(oi.sales), 2) AS avg_sales,
    ROUND(AVG(oi.profit), 2) AS avg_profit,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit,
    ROUND((SUM(oi.profit) / SUM(oi.sales)) * 100, 2) AS profit_margin_pct
FROM order_items oi
GROUP BY discount_slab
ORDER BY avg_profit DESC;



-- 4. Top Customers Summary (Customer Segmentation ke liye)
SELECT 
    c.customer_id,
    c.customer_name,
    c.segment,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit,
    ROUND((SUM(oi.profit) / SUM(oi.sales)) * 100, 2) AS profit_margin_pct
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name, c.segment
ORDER BY total_sales DESC;



-- 5. State Summary (Geographical Map Visual ke liye)
SELECT 
    o.state,
    o.region,
    COUNT(DISTINCT o.customer_id) AS total_customers,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit,
    ROUND((SUM(oi.profit) / SUM(oi.sales)) * 100, 2) AS profit_margin_pct
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
GROUP BY o.state, o.region
ORDER BY total_sales DESC;