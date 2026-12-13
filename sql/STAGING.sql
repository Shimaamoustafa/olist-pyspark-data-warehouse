CREATE TABLE stg.Customers

(
    customer_id VARCHAR(100),
    customer_unique_id VARCHAR(100),
    customer_zip_code_prefixl VARCHAR(255),
    customer_city VARCHAR(100),
   customer_state VARCHAR(100)
)
GO
create table stg.category
(
  product_category_name VARCHAR(255),
  product_category_name_english VARCHAR(255)
)
GO

create table stg.orders
(order_id VARCHAR(100) ,
customer_id VARCHAR(100),
order_status VARCHAR(100),
order_purchase_timestamp datetime,
 order_approved_at datetime,
 order_delivered_carrier_date datetime,
  order_delivered_customer_date datetime,
  order_estimated_delivery_date datetime,

)
GO
create table stg.items
(order_id VARCHAR(100),
order_item_id int,
product_id VARCHAR(100),
seller_id VARCHAR(100),
shipping_limit_date datetime,
price decimal(10,2),
freight_value decimal(10,2)
)
GO
create table stg.seller
(seller_id VARCHAR(100),
seller_zip_code_prefix VARCHAR(100),
seller_city VARCHAR(100),
seller_state VARCHAR(100)
)
GO
 create table stg.products
 (product_category_name VARCHAR(100),
 product_id VARCHAR(100),
 product_name_lenght decimal(10,2),
product_description_lenght decimal(10,2),
product_photos_qty decimal(10,2),
product_weight_g decimal(10,2),
product_length_cm decimal(10,2),
product_height_cm decimal(10,2),
product_width_cm decimal(10,2),
category_en VARCHAR(100)
 )
 GO

 SELECT
    TABLE_CATALOG,
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME LIKE '%Customer%';



SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'customers';

SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME LIKE '%customer%'
ORDER BY TABLE_SCHEMA, TABLE_NAME, ORDINAL_POSITION;

 -- Load Customers.
INSERT INTO stg.Customers
(
    customer_id,
    customer_unique_id ,
    customer_zip_code_prefixl ,
    customer_city ,
   customer_state
)
SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM [dbo].[customer];
select *from [dbo].[customer]
 -- Load category
 .
insert into stg.category
(
  product_category_name ,
  product_category_name_english
)
select product_category_name ,
  product_category_name_english

from [dbo].[category]
 -- Load orders
 insert into stg.orders
(order_id  ,
customer_id ,
order_status ,
order_purchase_timestamp ,
 order_approved_at ,
 order_delivered_carrier_date ,
  order_delivered_customer_date ,
  order_estimated_delivery_date

)select order_id  ,
customer_id ,
order_status ,
order_purchase_timestamp ,
 order_approved_at ,
 order_delivered_carrier_date ,
  order_delivered_customer_date ,
  order_estimated_delivery_date
  from [dbo].[order]
 ---load items

 insert into stg.items
(order_id,
order_item_id ,
product_id ,
seller_id ,
shipping_limit_date ,
price ,
freight_value

)select order_id,
order_item_id ,
product_id ,
seller_id ,
shipping_limit_date ,
price ,
freight_value
from [dbo].[items]



--load seller
insert into stg.seller
(seller_id ,
seller_zip_code_prefix ,
seller_city ,
seller_state
)select  seller_id ,
seller_zip_code_prefix ,
seller_city ,
seller_state from [dbo].[seller]

--load products
 insert into stg.products
 (product_category_name ,
 product_id ,
 product_name_lenght ,
product_description_lenght,
product_photos_qty ,
product_weight_g ,
product_length_cm ,
product_height_cm ,
product_width_cm ,
category_en
 )select product_category_name ,
 product_id ,
 product_name_lenght ,
product_description_lenght,
product_photos_qty ,
product_weight_g ,
product_length_cm ,
product_height_cm ,
product_width_cm ,
category_en
from [dbo].[products]
