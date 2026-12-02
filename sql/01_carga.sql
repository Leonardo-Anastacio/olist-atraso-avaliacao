CREATE OR REPLACE TABLE raw_orders AS
SELECT * FROM read_csv_auto('dados/brutos/olist_orders_dataset.csv');

CREATE OR REPLACE TABLE raw_order_items AS
SELECT * FROM read_csv_auto('dados/brutos/olist_order_items_dataset.csv');

CREATE OR REPLACE TABLE raw_order_reviews AS
SELECT * FROM read_csv_auto('dados/brutos/olist_order_reviews_dataset.csv');

CREATE OR REPLACE TABLE raw_order_payments AS
SELECT * FROM read_csv_auto('dados/brutos/olist_order_payments_dataset.csv');

CREATE OR REPLACE TABLE raw_sellers AS
SELECT * FROM read_csv_auto('dados/brutos/olist_sellers_dataset.csv');

CREATE OR REPLACE TABLE raw_geolocation AS
SELECT * FROM read_csv_auto('dados/brutos/olist_geolocation_dataset.csv');

CREATE OR REPLACE TABLE raw_product_category_name_translation AS
SELECT * FROM read_csv_auto('dados/brutos/product_category_name_translation.csv');

CREATE OR REPLACE TABLE raw_products AS
SELECT * FROM read_csv_auto('dados/brutos/olist_products_dataset.csv');

CREATE OR REPLACE TABLE raw_customers AS
SELECT * FROM read_csv_auto('dados/brutos/olist_customers_dataset.csv');
