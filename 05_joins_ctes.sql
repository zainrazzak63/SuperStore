use superstore;

SELECT 
    c.customer_id,
    c.customer_name,
    c.segment,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name, c.segment
ORDER BY total_sales DESC
LIMIT 10;

SELECT 
    p.category,
    p.sub_category,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category, p.sub_category
having total_profit <0
ORDER BY total_sales DESC;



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
    ROUND(SUM(oi.profit), 2) AS total_profit
FROM order_items oi
GROUP BY discount_slab
ORDER BY avg_profit DESC;


SELECT 
    ship_mode,
    COUNT(order_id) AS total_orders,
    ROUND(AVG(DATEDIFF(ship_date, order_date)), 1) AS avg_delivery_days
FROM orders
GROUP BY ship_mode
ORDER BY avg_delivery_days ASC;



SELECT 
    p.product_id,
    p.product_name,
    p.sub_category,
    COUNT(oi.row_id) AS times_ordered,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.sub_category
HAVING SUM(oi.profit) < 0
ORDER BY total_profit ASC;


WITH CustomerSales AS (
    SELECT 
        c.customer_id,
        c.customer_name,
        SUM(oi.sales) AS cust_sales
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    JOIN customers c ON o.customer_id = c.customer_id
    GROUP BY c.customer_id, c.customer_name
),
TotalStoreSales AS (
    SELECT SUM(sales) AS total_sales FROM order_items
)
select
cs.customer_id,
    cs.customer_name,
    ROUND(cs.cust_sales, 2) AS customer_total_spend,
    ROUND((cs.cust_sales / tss.total_sales) * 100, 4) AS percentage_share_of_total_sales
FROM CustomerSales cs
CROSS JOIN TotalStoreSales tss
ORDER BY customer_total_spend DESC
LIMIT 10;