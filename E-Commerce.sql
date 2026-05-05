CREATE DATABASE ecommerce_db;
USE DATABASE ecommerce_db;

CREATE SCHEMA raw_schema;
CREATE SCHEMA analytics_schema;

USE SCHEMA raw_schema;

CREATE WAREHOUSE ecommerce_wh
WITH WAREHOUSE_SIZE = 'XSMALL';

USE WAREHOUSE ecommerce_wh;

CREATE STAGE ecommerce_stage;

//ORDERS RAW TABLE
CREATE TABLE raw_orders (
    order_id STRING,
    customer_id STRING,
    order_status STRING,
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);
DROP TABLE raw_orders;

//ORDER ITEMS RAW TABLE
CREATE TABLE raw_order_items (
    order_id STRING,
    order_item_id INT,
    product_id STRING,
    seller_id STRING,
    shipping_limit_date TIMESTAMP,
    price FLOAT,
    freight_value FLOAT
);
DROP TABLE raw_order_items;

//PAYMENTS RAW TABLE
CREATE TABLE raw_payments (
    order_id STRING,
    payment_sequential INTEGER,
    payment_type STRING,
    payment_installments INTEGER,
    payment_value FLOAT
);
DROP TABLE raw_payments;

//CUSTOMERS RAW TABLE
CREATE TABLE raw_customers (
    customer_id STRING,
    customer_unique_id STRING,
    customer_zip_code_prefix STRING,
    customer_city STRING,
    customer_state STRING
);
DROP TABLE raw_customers;

//PRODUCTS RAW TABLE
CREATE TABLE raw_products (
    product_id STRING,
    product_category_name STRING,
    product_name_length INTEGER,
    product_description_length INTEGER,
    products_photos_qty INTEGER,
    product_weight_g INTEGER,
    product_length_cm INTEGER,
    product_height_cm INTEGER,
    product_width_cm INTEGER
);
DROP TABLE raw_products;

//SELLERS RAW TABLE
CREATE TABLE raw_sellers (
    seller_id STRING,
    seller_zip_code_prefix STRING,
    seller_city STRING,
    seller_state STRING
);
DROP TABLE raw_sellers;

//COPYING CSV FILE DATA INTO THESE RAW TABLES

COPY INTO raw_orders
FROM @ecommerce_stage/olist_orders_dataset.csv
FILE_FORMAT = (TYPE = 'CSV' SKIP_HEADER = 1);

COPY INTO raw_order_items
FROM @ecommerce_stage/olist_order_items_dataset.csv
FILE_FORMAT = (TYPE = 'CSV' SKIP_HEADER = 1);

COPY INTO raw_payments
FROM @ecommerce_stage/olist_order_payments_dataset.csv
FILE_FORMAT = (TYPE = 'CSV' SKIP_HEADER = 1);

COPY INTO raw_customers
FROM @ecommerce_stage/olist_customers_dataset.csv
FILE_FORMAT = (TYPE = 'CSV' SKIP_HEADER = 1);

COPY INTO raw_products
FROM @ecommerce_stage/olist_products_dataset.csv
FILE_FORMAT = (TYPE = 'CSV' SKIP_HEADER = 1);

COPY INTO raw_sellers
FROM @ecommerce_stage/olist_sellers_dataset.csv
FILE_FORMAT = (TYPE = 'CSV' SKIP_HEADER = 1)
ON_ERROR = 'CONTINUE';

//CREATING PIPES FOR ALL TABLES FOR AUTOMATIC STORAGE
CREATE PIPE orders_pipe AS
COPY INTO raw_orders
FROM @ecommerce_stage/olist_orders_dataset.csv
FILE_FORMAT = (TYPE = 'CSV' SKIP_HEADER=1);

CREATE PIPE order_items_pipe AS
COPY INTO raw_order_items
FROM @ecommerce_stage/olist_order_items_dataset.csv
FILE_FORMAT = (TYPE = 'CSV' SKIP_HEADER = 1);

CREATE PIPE payments_pipe AS
COPY INTO raw_payments
FROM @ecommerce_stage/olist_order_payments_dataset.csv
FILE_FORMAT = (TYPE = 'CSV' SKIP_HEADER = 1);

CREATE PIPE customers_pipe AS
COPY INTO raw_customers
FROM @ecommerce_stage/olist_customers_dataset.csv
FILE_FORMAT = (TYPE = 'CSV' SKIP_HEADER = 1);

CREATE PIPE products_pipe AS
COPY INTO raw_products
FROM @ecommerce_stage/olist_products_dataset.csv
FILE_FORMAT = (TYPE = 'CSV' SKIP_HEADER = 1);

CREATE PIPE sellers_pipe AS
COPY INTO raw_sellers
FROM @ecommerce_stage/olist_sellers_dataset.csv
FILE_FORMAT = (TYPE = 'CSV' SKIP_HEADER = 1);

ALTER PIPE orders_pipe REFRESH;

CREATE TABLE clean_orders AS
SELECT *
FROM raw_orders
WHERE order_status = 'delivered';

//CREATING FACT TABLE
USE SCHEMA analytics_schema;

CREATE TABLE fact_orders AS
SELECT 
    o.order_id,
    o.customer_id,
    i.product_id,
    i.seller_id,
    p.payment_value,
    i.price,
    i.freight_value,
    o.order_purchase_timestamp AS order_date
FROM raw_schema.raw_orders o
JOIN raw_schema.raw_order_items i 
    ON o.order_id = i.order_id
JOIN raw_schema.raw_payments p 
    ON o.order_id = p.order_id;

//CREATING DIMENSION TABLES

CREATE TABLE customer_dim AS
SELECT DISTINCT 
    customer_id,
    customer_city,
    customer_state
FROM raw_schema.raw_customers;

CREATE TABLE product_dim AS
SELECT DISTINCT 
    product_id,
    product_category_name
FROM raw_schema.raw_products;

CREATE TABLE seller_dim AS
SELECT DISTINCT 
    seller_id,
    seller_city
FROM raw_schema.raw_sellers;

CREATE TABLE monthly_sales AS
SELECT 
    DATE_TRUNC('month', order_date) AS month,
    SUM(payment_value) AS total_sales
FROM fact_orders
GROUP BY month;

SELECT * FROM monthly_sales;

