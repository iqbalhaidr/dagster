-- Create user account (read only account)
CREATE USER rawdb_read_ecommerce WITH ENCRYPTED PASSWORD 'rawdb_read_ecommerce';
CREATE USER rawdb_read_marketing WITH ENCRYPTED PASSWORD 'rawdb_read_marketing';

-- Create database
CREATE DATABASE ecommerce WITH OWNER rawdb_superadmin;
CREATE DATABASE marketing WITH OWNER rawdb_superadmin;

-- [OPTIONAL] No one can connect to db unless given permission
REVOKE ALL ON DATABASE ecommerce FROM PUBLIC;
REVOKE ALL ON DATABASE marketing FROM PUBLIC;

-- Grant connections to authorized account
GRANT CONNECT ON DATABASE ecommerce TO rawdb_read_ecommerce;
GRANT CONNECT ON DATABASE marketing TO rawdb_read_marketing;

-- Create table schema

-- ecommerce tables
\c ecommerce

CREATE TABLE IF NOT EXISTS order_customer (
    customer_id                 uuid,
    customer_unique_id          uuid,
    customer_zip_code_prefix    char(5),
    customer_city               varchar,
    customer_state              char(2)
);

CREATE TABLE IF NOT EXISTS seller (
    seller_id                   uuid,
    seller_zip_code_prefix      char(5),
    seller_city                 varchar,
    seller_state                char(2)
);

CREATE TABLE IF NOT EXISTS product (
    product_id                  uuid,
    product_category_name       varchar,
    product_name_lenght         smallint,
    product_description_lenght  smallint,
    product_photos_qty          smallint,
    product_weight_g            int,
    product_length_cm           smallint,
    product_height_cm           smallint, 
    product_width_cm            smallint
);

CREATE TABLE IF NOT EXISTS orders (
    order_id                    uuid,
    customer_id                 uuid,
    order_status                varchar,
    order_purchase_timestamp    timestamp,
    order_approved_at           timestamp,
    order_delivered_carrier_date    timestamp,
    order_delivered_customer_date   timestamp,
    order_estimated_delivery_date   timestamp
);

CREATE TABLE IF NOT EXISTS order_payment (
    order_id                    uuid,
    payment_sequential          smallint,
    payment_type                varchar,
    payment_installments        smallint,
    payment_value               numeric(7, 2)
);

CREATE TABLE IF NOT EXISTS geolocation (
    geolocation_zip_code_prefix char(5),
    geolocation_lat             double precision,
    geolocation_lng             double precision,
    customer_city               varchar,
    customer_state              char(2)
);

CREATE TABLE IF NOT EXISTS order_item (
    order_id                    uuid,
    order_item_id               smallint,
    product_id                  uuid,
    seller_id                   uuid,
    shipping_limit_date         timestamp,
    price                       numeric(6, 2),
    freight_value               numeric(5, 2)
);

CREATE TABLE IF NOT EXISTS order_review (
    review_id                   uuid,
    order_id                    uuid,
    review_score                smallint,
    review_comment_title        varchar,
    review_comment_message      varchar,
    review_creation_date        timestamp,
    review_answer_timestamp     timestamp
);

CREATE TABLE IF NOT EXISTS category_translation (
    product_category_name           varchar,
    product_category_name_english   varchar
);

-- marketing tables
\c marketing

CREATE TABLE IF NOT EXISTS closed_deal (
    mql_id                      uuid,
    seller_id                   uuid,
    sdr_id                      uuid,
    sr_id                       uuid,
    won_date                    timestamp,
    business_segment            varchar,
    lead_type                   varchar,
    lead_behaviour_profile      varchar,
    has_company                 boolean,
    has_gtin                    boolean,
    average_stock               varchar,
    business_type               varchar,
    declared_product_catalog_size   numeric(5,1),
    declared_monthly_revenue    numeric(9,1)
);

CREATE TABLE IF NOT EXISTS marketing_lead (
    mql_id                      uuid,
    first_contact_date          timestamp,
    landing_page_id             uuid,
    origin                      varchar
);

-- Copy CSV data to postgre

-- ecommerce tables
\c ecommerce

COPY order_customer (customer_id, customer_unique_id,
    customer_zip_code_prefix, customer_city, customer_state)
FROM '/tmp/csv/commerce/olist_customers_dataset.csv'
WITH (FORMAT csv, HEADER true);

COPY seller
FROM '/tmp/csv/commerce/olist_sellers_dataset.csv'
WITH (FORMAT csv, HEADER true);

COPY product
FROM '/tmp/csv/commerce/olist_products_dataset.csv'
WITH (FORMAT csv, HEADER true);

COPY orders
FROM '/tmp/csv/commerce/olist_orders_dataset.csv'
WITH (FORMAT csv, HEADER true);

COPY order_payment
FROM '/tmp/csv/commerce/olist_order_payments_dataset.csv'
WITH (FORMAT csv, HEADER true);

COPY geolocation
FROM '/tmp/csv/commerce/olist_geolocation_dataset.csv'
WITH (FORMAT csv, HEADER true);

COPY order_item
FROM '/tmp/csv/commerce/olist_order_items_dataset.csv'
WITH (FORMAT csv, HEADER true);

COPY order_review
FROM '/tmp/csv/commerce/olist_order_reviews_dataset.csv'
WITH (FORMAT csv, HEADER true);

COPY category_translation
FROM '/tmp/csv/commerce/product_category_name_translation.csv'
WITH (FORMAT csv, HEADER true);

-- marketing tables
\c marketing

COPY closed_deal
FROM '/tmp/csv/marketing/olist_closed_deals_dataset.csv'
WITH (FORMAT csv, HEADER true);

COPY marketing_lead
FROM '/tmp/csv/marketing/olist_marketing_qualified_leads_dataset.csv'
WITH (FORMAT csv, HEADER true);