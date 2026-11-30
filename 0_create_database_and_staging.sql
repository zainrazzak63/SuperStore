create database if not exists superstore;
use superstore;

select * from stg_superstore;
select count(*) from stg_superstore;


SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT `Row ID`) AS unique_ids,
    MIN(`Row ID`) AS first_id,
    MAX(`Row ID`) AS last_id
FROM stg_superstore;


SET SESSION cte_max_recursion_depth = 10000;
WITH RECURSIVE numbers AS (
    SELECT 1 AS id
    UNION ALL
    SELECT id + 1
    FROM numbers
    WHERE id < 9994
)
SELECT numbers.id AS missing_row_id
FROM numbers
LEFT JOIN stg_superstore s
    ON numbers.id = s.`Row ID`
WHERE s.`Row ID` IS NULL;



SELECT
    `Row ID`,
    COUNT(*) AS duplicate_count
FROM stg_superstore
GROUP BY `Row ID`
HAVING COUNT(*) > 1;

describe stg_superstore;



CREATE TABLE stg_superstore_raw (
    `Row ID` INT,
    `Order ID` VARCHAR(50),
    `Order Date` VARCHAR(30),
    `Ship Date` VARCHAR(30),
    `Ship Mode` VARCHAR(50),
    `Customer ID` VARCHAR(50),
    `Customer Name` VARCHAR(100),
    `Segment` VARCHAR(50),
    `Country` VARCHAR(100),
    `City` VARCHAR(100),
    `State` VARCHAR(100),
    `Postal Code` VARCHAR(20),
    `Region` VARCHAR(50),
    `Product ID` VARCHAR(50),
    `Category` VARCHAR(50),
    `Sub-Category` VARCHAR(50),
    `Product Name` TEXT,
    `Sales` DECIMAL(12,4),
    `Quantity` INT,
    `Discount` DECIMAL(8,4),
    `Profit` DECIMAL(12,4)
);

set global local_infile = 1;

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Sample - Superstore.csv'

INTO TABLE stg_superstore_raw

CHARACTER SET latin1

FIELDS TERMINATED BY ','
ENCLOSED BY '"'

LINES TERMINATED BY '\r\n'

IGNORE 1 LINES

(
    `Row ID`,
    `Order ID`,
    `Order Date`,
    `Ship Date`,
    `Ship Mode`,
    `Customer ID`,
    `Customer Name`,
    `Segment`,
    `Country`,
    `City`,
    `State`,
    `Postal Code`,
    `Region`,
    `Product ID`,
    `Category`,
    `Sub-Category`,
    `Product Name`,
    `Sales`,
    `Quantity`,
    `Discount`,
    `Profit`
);
