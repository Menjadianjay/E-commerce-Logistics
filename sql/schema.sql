CREATE TABLE olist_customers_dataset (
	customer_id VARCHAR, 
	customer_unique_id VARCHAR, 
	customer_zip_code_prefix DECIMAL, 
	customer_city VARCHAR, 
	customer_state VARCHAR
);
CREATE TABLE olist_geolocation_dataset (
	geolocation_zip_code_prefix DECIMAL, 
	geolocation_lat DECIMAL, 
	geolocation_lng DECIMAL, 
	geolocation_city VARCHAR, 
	geolocation_state VARCHAR
);
CREATE TABLE olist_order_items_dataset (
	order_id VARCHAR, 
	order_item_id DECIMAL, 
	product_id VARCHAR, 
	seller_id VARCHAR, 
	shipping_limit_date TIMESTAMP WITHOUT TIME ZONE, 
	price DECIMAL, 
	freight_value DECIMAL
);
CREATE TABLE olist_order_payments_dataset (
	order_id VARCHAR, 
	payment_sequential DECIMAL, 
	payment_type VARCHAR, 
	payment_installments DECIMAL, 
	payment_value DECIMAL
);
CREATE TABLE olist_order_reviews_dataset (
	review_id VARCHAR, 
	order_id VARCHAR, 
	review_score DECIMAL, 
	review_comment_title VARCHAR, 
	review_comment_message VARCHAR, 
	review_creation_date TIMESTAMP WITHOUT TIME ZONE, 
	review_answer_timestamp TIMESTAMP WITHOUT TIME ZONE
);
CREATE TABLE olist_orders_dataset (
	order_id VARCHAR, 
	customer_id VARCHAR, 
	order_status VARCHAR, 
	order_purchase_timestamp TIMESTAMP WITHOUT TIME ZONE, 
	order_approved_at TIMESTAMP WITHOUT TIME ZONE, 
	order_delivered_carrier_date TIMESTAMP WITHOUT TIME ZONE, 
	order_delivered_customer_date TIMESTAMP WITHOUT TIME ZONE, 
	order_estimated_delivery_date TIMESTAMP WITHOUT TIME ZONE
);
CREATE TABLE olist_products_dataset (
	product_id VARCHAR, 
	product_category_name VARCHAR, 
	product_name_lenght DECIMAL, 
	product_description_lenght DECIMAL, 
	product_photos_qty DECIMAL, 
	product_weight_g DECIMAL, 
	product_length_cm DECIMAL, 
	product_height_cm DECIMAL, 
	product_width_cm DECIMAL
);
CREATE TABLE olist_sellers_dataset (
	seller_id VARCHAR, 
	seller_zip_code_prefix DECIMAL, 
	seller_city VARCHAR, 
	seller_state VARCHAR
);
CREATE TABLE product_category_name_translation (
	product_category_name VARCHAR, 
	product_category_name_english VARCHAR
);
