-- 1. List all tables and schemas
SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
  AND TABLE_SCHEMA IN ('stg', 'dw')
ORDER BY TABLE_SCHEMA, TABLE_NAME;
GO

-- 2. Inspect all columns and data types
SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    ORDINAL_POSITION,
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA IN ('stg', 'dw')
ORDER BY TABLE_SCHEMA, TABLE_NAME, ORDINAL_POSITION;
GO
SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'dw'
  AND TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;



-- 1. Inspect columns and data types
SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    ORDINAL_POSITION,
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dw'
ORDER BY TABLE_NAME, ORDINAL_POSITION;


-- 2. Check existing Primary Keys
SELECT
    t.name AS table_name,
    c.name AS primary_key_column
FROM sys.tables t
JOIN sys.schemas s
    ON t.schema_id = s.schema_id
JOIN sys.indexes i
    ON t.object_id = i.object_id
   AND i.is_primary_key = 1
JOIN sys.index_columns ic
    ON i.object_id = ic.object_id
   AND i.index_id = ic.index_id
JOIN sys.columns c
    ON ic.object_id = c.object_id
   AND ic.column_id = c.column_id
WHERE s.name = 'dw'
ORDER BY t.name, ic.key_ordinal;


-- 3. Check existing Foreign Keys
SELECT
    OBJECT_NAME(fk.parent_object_id) AS referencing_table,
    COL_NAME(fkc.parent_object_id, fkc.parent_column_id)
        AS referencing_column,
    OBJECT_NAME(fk.referenced_object_id) AS referenced_table,
    COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id)
        AS referenced_column
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc
    ON fk.object_id = fkc.constraint_object_id
JOIN sys.tables t
    ON t.object_id = fk.parent_object_id
JOIN sys.schemas s
    ON s.schema_id = t.schema_id
WHERE s.name = 'dw'
ORDER BY referencing_table;




SELECT 'dimCustomers.customer_id' AS key_name,
       COUNT(*) AS duplicate_count
FROM (
    SELECT customer_id
    FROM dw.dimCustomers
    GROUP BY customer_id
    HAVING COUNT(*) > 1
) AS d

UNION ALL

SELECT 'dimorders.order_id', COUNT(*)
FROM (
    SELECT order_id
    FROM dw.dimorders
    GROUP BY order_id
    HAVING COUNT(*) > 1
) AS d

UNION ALL

SELECT 'dimproducts.product_id', COUNT(*)
FROM (
    SELECT product_id
    FROM dw.dimproducts
    GROUP BY product_id
    HAVING COUNT(*) > 1
) AS d

UNION ALL

SELECT 'dimseller.seller_id', COUNT(*)
FROM (
    SELECT seller_id
    FROM dw.dimseller
    GROUP BY seller_id
    HAVING COUNT(*) > 1
) AS d

UNION ALL

SELECT 'dimcategory.product_category_name', COUNT(*)
FROM (
    SELECT product_category_name
    FROM dw.dimcategory
    GROUP BY product_category_name
    HAVING COUNT(*) > 1
) AS d;



SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT CONCAT(order_id, '|', order_item_id)) AS distinct_item_keys
FROM dw.factitems;


SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dw'
  AND (
       (TABLE_NAME = 'dimCustomers' AND COLUMN_NAME = 'customer_id')
    OR (TABLE_NAME = 'dimorders' AND COLUMN_NAME = 'order_id')
    OR (TABLE_NAME = 'dimproducts' AND COLUMN_NAME = 'product_id')
    OR (TABLE_NAME = 'dimseller' AND COLUMN_NAME = 'seller_id')
    OR (TABLE_NAME = 'factitems' AND COLUMN_NAME IN ('order_id', 'order_item_id'))
  )
ORDER BY TABLE_NAME, ORDINAL_POSITION;


SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dw'
  AND DATA_TYPE = 'varchar'
  AND COLUMN_NAME IN (
      'customer_id',
      'order_id',
      'product_id',
      'seller_id'
  )
ORDER BY TABLE_NAME, COLUMN_NAME;



ALTER TABLE dw.dimCustomers
ALTER COLUMN customer_id VARCHAR(100) NOT NULL;


SELECT COLUMN_NAME, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dw'
  AND TABLE_NAME = 'dimCustomers'
  AND COLUMN_NAME = 'customer_id';



ALTER TABLE dw.dimCustomers
ADD CONSTRAINT PK_dimCustomers
PRIMARY KEY (customer_id);



-- 1. Orders
ALTER TABLE dw.dimorders
ALTER COLUMN order_id VARCHAR(100) NOT NULL;

ALTER TABLE dw.dimorders
ADD CONSTRAINT PK_dimorders
PRIMARY KEY (order_id);


-- 2. Products
ALTER TABLE dw.dimproducts
ALTER COLUMN product_id VARCHAR(100) NOT NULL;

ALTER TABLE dw.dimproducts
ADD CONSTRAINT PK_dimproducts
PRIMARY KEY (product_id);


-- 3. Sellers
ALTER TABLE dw.dimseller
ALTER COLUMN seller_id VARCHAR(100) NOT NULL;

ALTER TABLE dw.dimseller
ADD CONSTRAINT PK_dimseller
PRIMARY KEY (seller_id);


-- 4. Fact Items
ALTER TABLE dw.factitems
ALTER COLUMN order_id VARCHAR(100) NOT NULL;

ALTER TABLE dw.factitems
ALTER COLUMN order_item_id INT NOT NULL;

ALTER TABLE dw.factitems
ADD CONSTRAINT PK_factitems
PRIMARY KEY (order_id, order_item_id);


SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    COLUMN_NAME,
    ORDINAL_POSITION
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'dw'
  AND CONSTRAINT_NAME LIKE 'PK_%'
ORDER BY TABLE_NAME, CONSTRAINT_NAME, ORDINAL_POSITION;


-- 1. Orders without a matching customer
SELECT COUNT(*) AS unmatched_orders_customers
FROM dw.dimorders o
LEFT JOIN dw.dimCustomers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- 2. Fact items without a matching order
SELECT COUNT(*) AS unmatched_fact_orders
FROM dw.factitems f
LEFT JOIN dw.dimorders o
    ON f.order_id = o.order_id
WHERE o.order_id IS NULL;


-- 3. Fact items without a matching product
SELECT COUNT(*) AS unmatched_fact_products
FROM dw.factitems f
LEFT JOIN dw.dimproducts p
    ON f.product_id = p.product_id
WHERE p.product_id IS NULL;


-- 4. Fact items without a matching seller
SELECT COUNT(*) AS unmatched_fact_sellers
FROM dw.factitems f
LEFT JOIN dw.dimseller s
    ON f.seller_id = s.seller_id
WHERE s.seller_id IS NULL;



-- 1. Check NULLs and total rows in category
SELECT
    COUNT(*) AS total_rows,
    COUNT(product_category_name) AS non_null_categories,
    COUNT(DISTINCT product_category_name) AS distinct_categories
FROM dw.dimcategory;


-- 2. Categories in products that do not exist in dimcategory
SELECT COUNT(*) AS unmatched_product_categories
FROM dw.dimproducts p
LEFT JOIN dw.dimcategory c
    ON p.product_category_name = c.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND c.product_category_name IS NULL;


-- 3. Products with no category assigned
SELECT COUNT(*) AS products_without_category
FROM dw.dimproducts
WHERE product_category_name IS NULL;



SELECT DISTINCT
    p.product_category_name
FROM dw.dimproducts p
LEFT JOIN dw.dimcategory c
    ON p.product_category_name = c.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND c.product_category_name IS NULL
ORDER BY p.product_category_name;


SELECT DISTINCT
    product_category_name
FROM stg.products
WHERE product_category_name IN (
    'pc_gamer',
    'portateis_cozinha_e_preparadores_de_alimentos'
);


SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'stg'
  AND TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;



SELECT
    s.product_category_name,
    s.product_category_name_english
FROM stg.category AS s
LEFT JOIN dw.dimcategory AS d
    ON s.product_category_name = d.product_category_name
WHERE d.product_category_name IS NULL
ORDER BY s.product_category_name;


SELECT DISTINCT
    p.category_en
FROM stg.products AS p
LEFT JOIN stg.category AS c
    ON p.category_en = c.product_category_name_english
WHERE p.category_en IS NOT NULL
  AND c.product_category_name_english IS NULL
ORDER BY p.category_en ;



SELECT COUNT(DISTINCT p.product_category_name)
    AS missing_category_count
FROM stg.products AS p
LEFT JOIN stg.category AS c
    ON p.product_category_name = c.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND c.product_category_name IS NULL;


INSERT INTO dw.dimcategory (
    product_category_name,
    product_category_name_english
)
SELECT
    p.product_category_name,
    NULL
FROM stg.products AS p
WHERE p.product_category_name IN (
    'pc_gamer',
    'portateis_cozinha_e_preparadores_de_alimentos'
)
AND NOT EXISTS (
    SELECT 1
    FROM dw.dimcategory AS c
    WHERE c.product_category_name = p.product_category_name
)
GROUP BY p.product_category_name;



SELECT
    COUNT(*) AS total_categories,
    COUNT(product_category_name_english) AS translated_categories
FROM dw.dimcategory;



SELECT
    COUNT(*) AS products_without_category
FROM dw.dimproducts
WHERE product_category_name IS NULL;


SELECT COUNT(*) AS unmatched_categories
FROM dw.dimproducts AS p
LEFT JOIN dw.dimcategory AS c
    ON p.product_category_name = c.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND c.product_category_name IS NULL;



ALTER TABLE dw.dimcategory
ALTER COLUMN product_category_name VARCHAR(100) NOT NULL;




ALTER TABLE dw.dimcategory
ADD CONSTRAINT PK_dimcategory
PRIMARY KEY (product_category_name);


ALTER TABLE dw.dimproducts
ADD CONSTRAINT FK_dimproducts_dimcategory
FOREIGN KEY (product_category_name)
REFERENCES dw.dimcategory (product_category_name);


SELECT
    fk.name AS foreign_key_name,
    OBJECT_SCHEMA_NAME(fk.parent_object_id) AS referencing_schema,
    OBJECT_NAME(fk.parent_object_id) AS referencing_table,
    COL_NAME(
        fkc.parent_object_id,
        fkc.parent_column_id
    ) AS referencing_column,
    OBJECT_NAME(fk.referenced_object_id) AS referenced_table,
    COL_NAME(
        fkc.referenced_object_id,
        fkc.referenced_column_id
    ) AS referenced_column
FROM sys.foreign_keys AS fk
INNER JOIN sys.foreign_key_columns AS fkc
    ON fk.object_id = fkc.constraint_object_id
WHERE OBJECT_SCHEMA_NAME(fk.parent_object_id) = 'dw'
ORDER BY referencing_table, foreign_key_name;


SELECT
    'Primary Keys' AS constraint_type,
    COUNT(*) AS total_constraints
FROM sys.key_constraints
WHERE type = 'PK'
  AND SCHEMA_NAME(
      OBJECTPROPERTY(parent_object_id, 'SchemaId')
  ) = 'dw'

UNION ALL

SELECT
    'Foreign Keys',
    COUNT(*)
FROM sys.foreign_keys
WHERE SCHEMA_NAME(
    OBJECTPROPERTY(parent_object_id, 'SchemaId')
) = 'dw';



SELECT
    fk.name AS foreign_key_name,
    OBJECT_SCHEMA_NAME(fk.parent_object_id) AS referencing_schema,
    OBJECT_NAME(fk.parent_object_id) AS referencing_table,
    COL_NAME(
        fkc.parent_object_id,
        fkc.parent_column_id
    ) AS referencing_column,
    OBJECT_SCHEMA_NAME(fk.referenced_object_id) AS referenced_schema,
    OBJECT_NAME(fk.referenced_object_id) AS referenced_table,
    COL_NAME(
        fkc.referenced_object_id,
        fkc.referenced_column_id
    ) AS referenced_column
FROM sys.foreign_keys AS fk
INNER JOIN sys.foreign_key_columns AS fkc
    ON fk.object_id = fkc.constraint_object_id
WHERE OBJECT_SCHEMA_NAME(fk.parent_object_id) = 'dw';



-- 1. Orders -> Customers
ALTER TABLE dw.dimorders
ADD CONSTRAINT FK_dimorders_dimCustomers
FOREIGN KEY (customer_id)
REFERENCES dw.dimCustomers (customer_id);


-- 2. Fact Items -> Orders
ALTER TABLE dw.factitems
ADD CONSTRAINT FK_factitems_dimorders
FOREIGN KEY (order_id)
REFERENCES dw.dimorders (order_id);


-- 3. Fact Items -> Products
ALTER TABLE dw.factitems
ADD CONSTRAINT FK_factitems_dimproducts
FOREIGN KEY (product_id)
REFERENCES dw.dimproducts (product_id);


-- 4. Fact Items -> Sellers
ALTER TABLE dw.factitems
ADD CONSTRAINT FK_factitems_dimseller
FOREIGN KEY (seller_id)
REFERENCES dw.dimseller (seller_id);



SELECT COUNT(*) AS total_foreign_keys
FROM sys.foreign_keys
WHERE OBJECT_SCHEMA_NAME(parent_object_id) = 'dw';



SELECT COUNT(*) AS total_foreign_keys
FROM sys.foreign_keys
WHERE OBJECT_SCHEMA_NAME(parent_object_id) = 'dw';



SELECT
    c.product_category_name,
    c.product_category_name_english,
    COUNT(*) AS total_items,
    SUM(f.price) AS total_sales,
    SUM(f.freight_value) AS total_freight
FROM dw.factitems AS f
INNER JOIN dw.dimproducts AS p
    ON f.product_id = p.product_id
LEFT JOIN dw.dimcategory AS c
    ON p.product_category_name = c.product_category_name
GROUP BY
    c.product_category_name,
    c.product_category_name_english
ORDER BY total_sales DESC;



SELECT
    COUNT(*) AS total_fact_rows,
    SUM(price) AS total_sales,
    SUM(freight_value) AS total_freight
FROM dw.factitems;


WITH CategoryReport AS (
    SELECT
        c.product_category_name,
        COUNT(*) AS total_items,
        SUM(f.price) AS total_sales,
        SUM(f.freight_value) AS total_freight
    FROM dw.factitems AS f
    INNER JOIN dw.dimproducts AS p
        ON f.product_id = p.product_id
    LEFT JOIN dw.dimcategory AS c
        ON p.product_category_name = c.product_category_name
    GROUP BY
        c.product_category_name
)
SELECT
    SUM(total_items) AS report_total_items,
    SUM(total_sales) AS report_total_sales,
    SUM(total_freight) AS report_total_freight
FROM CategoryReport;


SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT f.order_id) AS distinct_orders,
    SUM(f.price) AS total_sales,
    SUM(f.freight_value) AS total_freight
FROM dw.factitems AS f
INNER JOIN dw.dimproducts AS p
    ON f.product_id = p.product_id;


    SELECT
    COUNT(*) AS total_rows,
    SUM(f.price) AS total_sales,
    SUM(f.freight_value) AS total_freight
FROM dw.factitems AS f
INNER JOIN dw.dimseller AS s
    ON f.seller_id = s.seller_id;



    SELECT
    COUNT(*) AS total_rows,
    SUM(f.price) AS total_sales,
    SUM(f.freight_value) AS total_freight
FROM dw.factitems AS f
INNER JOIN dw.dimorders AS o
    ON f.order_id = o.order_id;

    SELECT
    COUNT(*) AS total_rows,
    SUM(f.price) AS total_sales,
    SUM(f.freight_value) AS total_freight
FROM dw.factitems AS f
INNER JOIN dw.dimproducts AS p
    ON f.product_id = p.product_id
LEFT JOIN dw.dimcategory AS c
    ON p.product_category_name = c.product_category_name;




    WITH CategoryReport AS (
    SELECT
        COALESCE(
            c.product_category_name,
            'UNKNOWN'
        ) AS category_name,
        COUNT(*) AS total_items,
        SUM(f.price) AS total_sales,
        SUM(f.freight_value) AS total_freight
    FROM dw.factitems AS f
    INNER JOIN dw.dimproducts AS p
        ON f.product_id = p.product_id
    LEFT JOIN dw.dimcategory AS c
        ON p.product_category_name = c.product_category_name
    GROUP BY
        COALESCE(
            c.product_category_name,
            'UNKNOWN'
        )
)
SELECT
    SUM(total_items) AS report_total_items,
    SUM(total_sales) AS report_total_sales,
    SUM(total_freight) AS report_total_freight
FROM CategoryReport;
