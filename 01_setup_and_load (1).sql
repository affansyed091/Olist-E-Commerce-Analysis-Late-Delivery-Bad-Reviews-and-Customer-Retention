-- PART 1: create empty tables, then fill them from the CSV files.
-- Safe to run again: it removes the old tables first.
DROP VIEW IF EXISTS order_facts;
DROP TABLE IF EXISTS customers, orders, order_items, payments, reviews, products, sellers, translation;

CREATE TABLE customers (customer_id text PRIMARY KEY, customer_unique_id text,
    customer_zip_code_prefix text, customer_city text, customer_state text);
CREATE TABLE orders (order_id text PRIMARY KEY, customer_id text, order_status text,
    order_purchase_timestamp timestamp, order_approved_at timestamp,
    order_delivered_carrier_date timestamp, order_delivered_customer_date timestamp,
    order_estimated_delivery_date timestamp);
CREATE TABLE order_items (order_id text, order_item_id int, product_id text, seller_id text,
    shipping_limit_date timestamp, price numeric, freight_value numeric);
CREATE TABLE payments (order_id text, payment_sequential int, payment_type text,
    payment_installments int, payment_value numeric);
CREATE TABLE reviews (review_id text, order_id text, review_score int, review_comment_title text,
    review_comment_message text, review_creation_date timestamp, review_answer_timestamp timestamp);
CREATE TABLE products (product_id text PRIMARY KEY, product_category_name text,
    product_name_lenght numeric, product_description_lenght numeric, product_photos_qty numeric,
    product_weight_g numeric, product_length_cm numeric, product_height_cm numeric, product_width_cm numeric);
CREATE TABLE sellers (seller_id text PRIMARY KEY, seller_zip_code_prefix text,
    seller_city text, seller_state text);
CREATE TABLE translation (product_category_name text, product_category_name_english text);

COPY customers   FROM 'C:/Users/Public/olist/olist_customers_dataset.csv'      WITH (FORMAT csv, HEADER, ENCODING 'UTF8');
COPY orders      FROM 'C:/Users/Public/olist/olist_orders_dataset.csv'         WITH (FORMAT csv, HEADER, ENCODING 'UTF8');
COPY order_items FROM 'C:/Users/Public/olist/olist_order_items_dataset.csv'    WITH (FORMAT csv, HEADER, ENCODING 'UTF8');
COPY payments    FROM 'C:/Users/Public/olist/olist_order_payments_dataset.csv' WITH (FORMAT csv, HEADER, ENCODING 'UTF8');
COPY reviews     FROM 'C:/Users/Public/olist/olist_order_reviews_dataset.csv'  WITH (FORMAT csv, HEADER, ENCODING 'UTF8');
COPY products    FROM 'C:/Users/Public/olist/olist_products_dataset.csv'       WITH (FORMAT csv, HEADER, ENCODING 'UTF8');
COPY sellers     FROM 'C:/Users/Public/olist/olist_sellers_dataset.csv'        WITH (FORMAT csv, HEADER, ENCODING 'UTF8');
COPY translation FROM 'C:/Users/Public/olist/product_category_name_translation.csv' WITH (FORMAT csv, HEADER, ENCODING 'UTF8');

-- Check the row counts
SELECT 'customers' AS table_name, COUNT(*) FROM customers
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'reviews', COUNT(*) FROM reviews
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'translation', COUNT(*) FROM translation;
