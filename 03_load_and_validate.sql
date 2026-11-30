use superstore;

select
(select count(*) from stg_superstore_raw) as staging_total_row,
(select count(*) from order_items) as normalized_total_rows;


select
(select round(sum(sales), 4) from stg_superstore_raw) as staging_total_sales,
(select round(sum(sales),4) from order_items) as normalized_total_sales;

select
(select round(sum(profit), 4) from stg_superstore_raw) as staging_total_profit,
(select round(sum(profit),4) from order_items) as normalized_total_profit;


select count(*) as orphan_order_item
from order_items oi
left join orders o
on oi.order_id = o.order_id
where o.order_id is null;

select count(*) as orphan_products
from order_items oi
left join products p on oi.product_id = p.product_id
where p.product_id is null