-- Olist Brazilian E-Commerce: tworzenie bazy, tabel i ładowanie CSV
-- Uruchamiać przez psql z folderu projektu (patrz README.md / setup.bat)

-- 1. Baza danych (jeśli już istnieje, psql pokaże błąd i pójdzie dalej)
CREATE DATABASE olist;
\c olist
SET client_encoding TO 'UTF8';

-- 2. Usunięcie tabel (pozwala uruchomić skrypt ponownie od zera)
DROP TABLE IF EXISTS order_reviews, order_payments, order_items, orders,
    customers, products, sellers, geolocation, product_category_name_translation CASCADE;

-- 3. Tabele
CREATE TABLE customers (
    customer_id              TEXT PRIMARY KEY,
    customer_unique_id       TEXT NOT NULL,
    customer_zip_code_prefix TEXT,
    customer_city            TEXT,
    customer_state           CHAR(2)
);

CREATE TABLE geolocation (
    geolocation_zip_code_prefix TEXT,
    geolocation_lat             NUMERIC,
    geolocation_lng             NUMERIC,
    geolocation_city            TEXT,
    geolocation_state           CHAR(2)
);

CREATE TABLE sellers (
    seller_id              TEXT PRIMARY KEY,
    seller_zip_code_prefix TEXT,
    seller_city            TEXT,
    seller_state           CHAR(2)
);

CREATE TABLE product_category_name_translation (
    product_category_name         TEXT PRIMARY KEY,
    product_category_name_english TEXT
);

-- Uwaga: literówki "lenght" są w oryginalnych danych
CREATE TABLE products (
    product_id                 TEXT PRIMARY KEY,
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
    order_id                      TEXT PRIMARY KEY,
    customer_id                   TEXT,
    order_status                  TEXT,
    order_purchase_timestamp      TIMESTAMP,
    order_approved_at             TIMESTAMP,
    order_delivered_carrier_date  TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);

CREATE TABLE order_items (
    order_id            TEXT,
    order_item_id       INTEGER,
    product_id          TEXT,
    seller_id           TEXT,
    shipping_limit_date TIMESTAMP,
    price               NUMERIC(10,2),
    freight_value       NUMERIC(10,2),
    PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE order_payments (
    order_id             TEXT,
    payment_sequential   INTEGER,
    payment_type         TEXT,
    payment_installments INTEGER,
    payment_value        NUMERIC(10,2),
    PRIMARY KEY (order_id, payment_sequential)
);

-- review_id NIE jest unikalne w tych danych, dlatego brak klucza głównego
CREATE TABLE order_reviews (
    review_id               TEXT,
    order_id                TEXT,
    review_score            INTEGER,
    review_comment_title    TEXT,
    review_comment_message  TEXT,
    review_creation_date    TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);

-- 4. Ładowanie danych (\copy czyta pliki po stronie klienta, bez problemów z uprawnieniami)
\copy customers   FROM 'data/olist_customers_dataset.csv'      WITH (FORMAT csv, HEADER true)
\copy geolocation FROM 'data/olist_geolocation_dataset.csv'    WITH (FORMAT csv, HEADER true)
\copy sellers     FROM 'data/olist_sellers_dataset.csv'        WITH (FORMAT csv, HEADER true)
\copy product_category_name_translation FROM 'data/product_category_name_translation.csv' WITH (FORMAT csv, HEADER true)
\copy products    FROM 'data/olist_products_dataset.csv'       WITH (FORMAT csv, HEADER true)
\copy orders      FROM 'data/olist_orders_dataset.csv'         WITH (FORMAT csv, HEADER true)
\copy order_items FROM 'data/olist_order_items_dataset.csv'    WITH (FORMAT csv, HEADER true)
\copy order_payments FROM 'data/olist_order_payments_dataset.csv' WITH (FORMAT csv, HEADER true)
\copy order_reviews  FROM 'data/olist_order_reviews_dataset.csv'  WITH (FORMAT csv, HEADER true)

-- 5. Klucze obce (dodawane po załadowaniu danych)
ALTER TABLE orders         ADD FOREIGN KEY (customer_id) REFERENCES customers (customer_id);
ALTER TABLE order_items    ADD FOREIGN KEY (order_id)    REFERENCES orders (order_id);
ALTER TABLE order_items    ADD FOREIGN KEY (product_id)  REFERENCES products (product_id);
ALTER TABLE order_items    ADD FOREIGN KEY (seller_id)   REFERENCES sellers (seller_id);
ALTER TABLE order_payments ADD FOREIGN KEY (order_id)    REFERENCES orders (order_id);
ALTER TABLE order_reviews  ADD FOREIGN KEY (order_id)    REFERENCES orders (order_id);

-- 6. Kontrola: liczba wierszy w każdej tabeli
SELECT 'customers' AS table_name, COUNT(*) AS rows FROM customers
UNION ALL SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'product_category_name_translation', COUNT(*) FROM product_category_name_translation
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews;
