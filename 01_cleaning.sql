use superstore;

# check if row id is unique or not
select `Row ID`, count(*) as count
from stg_superstore_raw
group by `Row ID`
having count(*) > 1;

# check if these colums have duplicates value or not
select `Order ID`, `product name`, `sales`, `quantity`, `discount`, `profit`, count(*) as duplicate_count
from stg_superstore_raw
group by `Order ID`, `product name`, `sales`, `quantity`, `discount`, `profit`
having count(*) > 1;



# check each column if there is null values or not
select
sum(`Row ID` is null) as row_id_null,
sum(`Order ID` is null or `Order ID` = '') as order_id_null,
sum(`Order Date` is null) as order_date_null,
sum(`Ship Date` is null) as ship_date_null,
sum(`Ship Mode` is null or `Ship Mode` = '') as ship_mode_null,
sum(`Customer ID` is null or `Customer ID` = '') as Customer_ID_null,
sum(`Customer Name` is null or `Customer Name` = '') as Customer_Name_null,
sum(`Segment` is null or `Segment` = '') as Segment_null,
sum(`Country` is null or `Country` = '') as Country_null,
sum(`City` is null or `City` = '') as City_null,
sum(`State` is null or `State` = '') as State_null,
sum(`Postal Code` is null or `Postal Code` = '') as Postal_Code_null,
sum(`Region` is null or `Region` = '') as Region_null,
sum(`Product ID` is null or `Product ID` = '') as Product_ID_null,
sum(`Category` is null or `Category` = '') as Category_null,
sum(`Sub-Category` is null or `Sub-Category` = '') as Sub_Category_null,
sum(`Product Name` is null or `Product Name` = '') as Product_Name_null,
sum(`Sales` is null) as Sales_null,
sum(`Quantity` is null) as Quantity_null,
sum(`Discount` is null) as Discount_null,
sum(`Profit` is null) as Profit_null
from stg_superstore_raw;

select
  sum(`Order ID` <> TRIM(`Order ID`)) as Order_ID_space,
  sum(`Ship Mode` <> TRIM(`Ship Mode`)) as Ship_Mode_space,
  sum(`Customer ID` <> TRIM(`Customer ID`)) as Customer_ID_space,
  sum(`Customer Name` <> TRIM(`Customer Name`)) as Customer_Name_space,
  sum(`Segment` <> TRIM(`Segment`)) as Segment_space,
  sum(`Country` <> TRIM(`Country`)) as Country_space,
  sum(`City` <> TRIM(`City`)) as City_space,
  sum(`State` <> TRIM(`State`)) as State_space,
  sum(`Postal Code` <> TRIM(`Postal Code`)) as Postal_Code_space,
  sum(`Region` <> TRIM(`Region`)) as Region_space,
  sum(`Product ID` <> TRIM(`Product ID`)) as Product_ID_space,
  sum(`Category` <> TRIM(`Category`)) as Category_space,
  sum(`Sub-Category` <> TRIM(`Sub-Category`)) as Sub_Category_space,
  sum(`Product Name` <> TRIM(`Product Name`)) as Product_Name_space
from stg_superstore_raw;

set sql_safe_updates = 0;
update stg_superstore_raw set `product name` = trim(`product name`);
set sql_safe_updates = 1;


# Segment - 3 
select `Segment`, count(*) as total
from stg_superstore_raw
group by `Segment`;

# Ship Mode - 4 
select `Ship Mode`, count(*) as total
from stg_superstore_raw
group by `Ship Mode`;

# Region - 4
select `Region`, count(*) as total
from stg_superstore_raw
group by `Region`;

# Category - 3
select `Category`, count(*) as total
from stg_superstore_raw
group by `Category`;

# Sub-Category - 17 
select `Sub-Category`, count(*) as total
from stg_superstore_raw
group by `Sub-Category`
order by `Sub-Category`;

# Country - 1 
select `Country`, count(*) as total
from stg_superstore_raw
group by `Country`;


alter table stg_superstore_raw
add column `Order Date New` date,
add column `Ship Date New` date;

--  safety lock 
SET SQL_SAFE_UPDATES = 0;

-- dates  update 
update stg_superstore_raw
set `Order Date New` = STR_TO_DATE(`Order Date`, '%m/%d/%Y'),
    `Ship Date New` = STR_TO_DATE(`Ship Date`, '%m/%d/%Y');

-- lock on
SET SQL_SAFE_UPDATES = 1;


# check dates of ship and order
select `order id` , `ship date new`, `order date new` 
from stg_superstore_raw
where `ship date new` < `order date new`;

select
min(`ship date new`) as firstship,
max(`ship date new`) as lastship,
min(`order date new`) as firstorder,
max(`order date new`) as lastorder
from stg_superstore_raw;


select count(*) as wronge_discount
from stg_superstore_raw
where `discount` < 0  or `discount` > 1;

select count(*) as check_quantity
from stg_superstore_raw
where `quantity` <= 0;


select count(*) as check_sales
from stg_superstore_raw
where `sales` <= 0;

select count(*) as check_negative_profit
from stg_superstore_raw
where `profit` < 0;

select count(*) as check_profit, sum(`profit` < 0) as negative_profit, sum(`profit` >= 0) as positive_profit
from stg_superstore_raw;


select `product id` , count(distinct `product name`) as name_count
from stg_superstore_raw
group by `product id`
having count(distinct `product name`) > 1;

select s.`product id`, s.`product name`
from stg_superstore_raw s
join (
  select `product id` 
  from stg_superstore_raw
  group by `product id`
  having count(distinct `product name`) > 1
) t on s.`product id`= t.`product id`
order by s.`product id`;

select `order id` , count(distinct `customer id`) as customer_count
from stg_superstore_raw
group by `order id`
having count(distinct `customer id`) > 1;



select `postal code`, length(`postal code`) as code_length
from stg_superstore_raw
where length(`postal code`) < 5;

select count(*) astotal_rows,
count(distinct `order id`) as total_orders,
count(distinct `customer id`) as total_customers,
count(distinct `product id`) as total_product,
count(distinct `product name`) as total_products_name
from stg_superstore_raw