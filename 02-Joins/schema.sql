-- ============================================================================
-- Module 02: Joins
-- Dataset:   Brazilian E-Commerce Public Dataset by Olist
--            (olistbr/brazilian-ecommerce)
-- File:      schema.sql
-- Engine:    PostgreSQL 14+
-- ============================================================================

DROP TABLE IF EXISTS order_reviews;
DROP TABLE IF EXISTS order_payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS sellers;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS geolocation;
DROP TABLE IF EXISTS product_category_translation;

CREATE TABLE product_category_translation (
    product_category_name         TEXT    PRIMARY KEY,
    product_category_name_english TEXT    NOT NULL
);

CREATE TABLE geolocation (
    geolocation_zip_code_prefix TEXT            NOT NULL,
    geolocation_lat             NUMERIC(10, 6)  NOT NULL,
    geolocation_lng             NUMERIC(10, 6)  NOT NULL,
    geolocation_city            TEXT            NOT NULL,
    geolocation_state           CHAR(2)         NOT NULL
);

CREATE TABLE customers (
    customer_id              TEXT    PRIMARY KEY,
    customer_unique_id       TEXT    NOT NULL,
    customer_zip_code_prefix TEXT    NOT NULL,
    customer_city            TEXT    NOT NULL,
    customer_state           CHAR(2) NOT NULL
);

CREATE TABLE sellers (
    seller_id              TEXT    PRIMARY KEY,
    seller_zip_code_prefix TEXT    NOT NULL,
    seller_city            TEXT    NOT NULL,
    seller_state           CHAR(2) NOT NULL
);

CREATE TABLE products (
    product_id                 TEXT            PRIMARY KEY,
    product_category_name      TEXT,
    product_name_lenght        INTEGER,
    product_description_lenght INTEGER,
    product_photos_qty         INTEGER,
    product_weight_g           INTEGER,
    product_length_cm          INTEGER,
    product_height_cm          INTEGER,
    product_width_cm           INTEGER
);

CREATE TABLE orders (
    order_id                      TEXT        PRIMARY KEY,
    customer_id                   TEXT        NOT NULL REFERENCES customers (customer_id),
    order_status                  TEXT        NOT NULL,
    order_purchase_timestamp      TIMESTAMP   NOT NULL,
    order_approved_at             TIMESTAMP,
    order_delivered_carrier_date  TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP   NOT NULL
);

CREATE TABLE order_items (
    order_id            TEXT            NOT NULL REFERENCES orders (order_id),
    order_item_id       INTEGER         NOT NULL,
    product_id          TEXT            NOT NULL REFERENCES products (product_id),
    seller_id           TEXT            NOT NULL REFERENCES sellers (seller_id),
    shipping_limit_date TIMESTAMP       NOT NULL,
    price               NUMERIC(10, 2)  NOT NULL CHECK (price >= 0),
    freight_value       NUMERIC(10, 2)  NOT NULL CHECK (freight_value >= 0),
    PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE order_payments (
    order_id             TEXT            NOT NULL REFERENCES orders (order_id),
    payment_sequential   INTEGER         NOT NULL,
    payment_type         TEXT            NOT NULL,
    payment_installments INTEGER         NOT NULL CHECK (payment_installments >= 0),
    payment_value        NUMERIC(10, 2)  NOT NULL CHECK (payment_value >= 0),
    PRIMARY KEY (order_id, payment_sequential)
);

CREATE TABLE order_reviews (
    review_id               TEXT        NOT NULL,
    order_id                TEXT        NOT NULL REFERENCES orders (order_id),
    review_score            INTEGER     NOT NULL CHECK (review_score BETWEEN 1 AND 5),
    review_comment_title    TEXT,
    review_comment_message  TEXT,
    review_creation_date    TIMESTAMP   NOT NULL,
    review_answer_timestamp TIMESTAMP   NOT NULL,
    PRIMARY KEY (review_id, order_id)
);

-- Load raw CSV files via psql client-side \copy.
-- Run from the 02-Joins directory after unzipping into data/raw/.
\copy product_category_translation (product_category_name, product_category_name_english) FROM 'data/raw/product_category_name_translation.csv' WITH (FORMAT csv, HEADER true, NULL '');
\copy geolocation (geolocation_zip_code_prefix, geolocation_lat, geolocation_lng, geolocation_city, geolocation_state) FROM 'data/raw/olist_geolocation_dataset.csv' WITH (FORMAT csv, HEADER true, NULL '');
\copy customers (customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, customer_state) FROM 'data/raw/olist_customers_dataset.csv' WITH (FORMAT csv, HEADER true, NULL '');
\copy sellers (seller_id, seller_zip_code_prefix, seller_city, seller_state) FROM 'data/raw/olist_sellers_dataset.csv' WITH (FORMAT csv, HEADER true, NULL '');
\copy products (product_id, product_category_name, product_name_lenght, product_description_lenght, product_photos_qty, product_weight_g, product_length_cm, product_height_cm, product_width_cm) FROM 'data/raw/olist_products_dataset.csv' WITH (FORMAT csv, HEADER true, NULL '');
\copy orders (order_id, customer_id, order_status, order_purchase_timestamp, order_approved_at, order_delivered_carrier_date, order_delivered_customer_date, order_estimated_delivery_date) FROM 'data/raw/olist_orders_dataset.csv' WITH (FORMAT csv, HEADER true, NULL '');
\copy order_items (order_id, order_item_id, product_id, seller_id, shipping_limit_date, price, freight_value) FROM 'data/raw/olist_order_items_dataset.csv' WITH (FORMAT csv, HEADER true, NULL '');
\copy order_payments (order_id, payment_sequential, payment_type, payment_installments, payment_value) FROM 'data/raw/olist_order_payments_dataset.csv' WITH (FORMAT csv, HEADER true, NULL '');
\copy order_reviews (review_id, order_id, review_score, review_comment_title, review_comment_message, review_creation_date, review_answer_timestamp) FROM 'data/raw/olist_order_reviews_dataset.csv' WITH (FORMAT csv, HEADER true, NULL '');
