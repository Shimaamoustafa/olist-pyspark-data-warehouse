CREATE TABLE dw.dimCustomers
(
    customer_id VARCHAR(100),
    customer_unique_id VARCHAR(100),
    customer_zip_code_prefixl VARCHAR(255),
    customer_city VARCHAR(100),
   customer_state VARCHAR(100)
)
create table dw.dimcategory
(
  product_category_name VARCHAR(255),
  product_category_name_english VARCHAR(255)
)
GO

create table dw.dimorders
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

create table dw.seller
(seller_id VARCHAR(100),
seller_zip_code_prefix VARCHAR(100),
seller_city VARCHAR(100),
seller_state VARCHAR(100)
)

 create table dw.dimproducts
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
 create table dw.dimseller
(seller_id VARCHAR(100),
seller_zip_code_prefix VARCHAR(100),
seller_city VARCHAR(100),
seller_state VARCHAR(100)
)
GO



 -- Load Customers.
INSERT INTO [dw].[dimCustomers]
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
     customer_zip_code_prefixl,
    customer_city,
    customer_state
FROM [stg].[Customers];

 -- Load categor
insert into dw.dimcategory
(
  product_category_name ,
  product_category_name_english
)
select product_category_name ,
  product_category_name_english

from stg.category
 -- Load orders
 insert into dw.dimorders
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
  from stg.orders

--load seller
insert into dw.dimseller
(seller_id ,
seller_zip_code_prefix ,
seller_city ,
seller_state
)select  seller_id ,
seller_zip_code_prefix ,
seller_city ,
seller_state from stg.seller

--load products
 insert into dw.dimproducts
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
from stg.products
