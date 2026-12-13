
create table dw.factitems
(order_id VARCHAR(100),
order_item_id int,
product_id VARCHAR(100),
seller_id VARCHAR(100),
shipping_limit_date datetime,
price decimal(10,2),
freight_value decimal(10,2)
)
GO
insert into dw.factitems
(order_id ,
order_item_id ,
product_id ,
seller_id ,
shipping_limit_date ,
price ,
freight_value
)
select o.order_id,
order_item_id ,
p.product_id ,s.seller_id ,

shipping_limit_date ,
price ,
freight_value from [stg].[items]  join  [stg].[orders] o
on [stg].[items].order_id=o.order_id
join [stg].[products] p
on p.product_id=[stg].[items].product_id
join [stg].[seller] s
on s.seller_id=[stg].[items].seller_id
