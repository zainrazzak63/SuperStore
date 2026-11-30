use superstore;

SET foreign_key_checks = 0;

DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
## database design and normaLization
create table customers (
 customer_id varchar(50) primary key,
 customer_name varchar(255),
 segment varchar(100)
);
insert into customers (customer_id, customer_name, segment)
select distinct `customer id` , `customer name` ,`segment`
from stg_superstore_raw;


## resolving the 1-to-many product mapping error by assigning a consistent name by using min
create table products (
product_id varchar(50) primary key,
category varchar(100),
sub_category varchar(100),
product_name varchar(255) 
);
insert into products (product_id, category, sub_category, product_name)
select  `product id`, `category` , `sub-category`, min(`product name`)
from stg_superstore_raw
group by `product id`, `category` , `sub-category`;


CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    order_date DATE,
    ship_date DATE,
    ship_mode VARCHAR(50),
    customer_id VARCHAR(50),
    city VARCHAR(100),
    state VARCHAR(100),
    postal_code VARCHAR(20),
    region VARCHAR(50),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Index on Foreign Key for faster joins
CREATE INDEX idx_orders_customer ON orders(customer_id);

INSERT INTO orders (order_id, order_date, ship_date, ship_mode, customer_id, city, state, postal_code, region)
SELECT DISTINCT 
    `Order ID`, 
    `Order Date New`, 
    `Ship Date New`, 
    `Ship Mode`, 
    `Customer ID`, 
    `City`, 
    `State`, 
    `Postal Code`, 
    `Region`
FROM stg_superstore_raw;


-- 4. Order Items Table (Primary Key: row_id, Foreign Keys: order_id, product_id)
CREATE TABLE order_items (
    row_id INT PRIMARY KEY,
    order_id VARCHAR(50),
    product_id VARCHAR(50),
    sales DECIMAL(10, 4),
    quantity INT,
    discount DECIMAL(4, 2),
    profit DECIMAL(10, 4),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Indexes on Foreign Keys for high-performance querying
CREATE INDEX idx_items_order ON order_items(order_id);
CREATE INDEX idx_items_product ON order_items(product_id);

INSERT INTO order_items (row_id, order_id, product_id, sales, quantity, discount, profit)
SELECT 
    `Row ID`, 
    `Order ID`, 
    `Product ID`, 
    `Sales`, 
    `Quantity`, 
    `Discount`, 
    `Profit`
FROM stg_superstore_raw;

SET foreign_key_checks = 1;