CREATE DATABASE global_electronics_retail;
USE global_electronics_retail;
SELECT DATABASE();
CREATE TABLE customers (customer_key INT PRIMARY KEY,gender VARCHAR(20),customer_name VARCHAR(150),city VARCHAR(100),
state_code VARCHAR(30),state_name VARCHAR(100),zip_code VARCHAR(20),country VARCHAR(100),continent VARCHAR(50),birthday DATE);

CREATE TABLE products (product_key INT PRIMARY KEY,product_name VARCHAR(255),brand VARCHAR(100),color VARCHAR(50),unit_cost_usd DECIMAL(12,2),unit_price_usd DECIMAL(12,2),
    subcategory_key VARCHAR(20),subcategory VARCHAR(100),category_key VARCHAR(20),category VARCHAR(100));
    
CREATE TABLE stores (store_key INT PRIMARY KEY,country VARCHAR(100),state_name VARCHAR(100),square_meters INT,open_date DATE);

CREATE TABLE exchange_rates (rate_date DATE NOT NULL,currency_code VARCHAR(3) NOT NULL,exchange_rate DECIMAL(18,8),PRIMARY KEY (rate_date, currency_code));

CREATE TABLE sales (order_number INT NOT NULL,line_item INT NOT NULL,order_date DATE,delivery_date DATE,customer_key INT,store_key INT,product_key INT,quantity INT,
    currency_code VARCHAR(3),PRIMARY KEY (order_number, line_item));
    SHOW TABLES;
    
    SELECT COUNT(*) FROM raw_customers;
    SELECT * FROM raw_customers;
    select * from raw_products;
    SELECT COUNT(*) AS total_products FROM raw_products;
    select * from raw_stores;
    select * from raw_exchange_rates;
    select * from raw_sales;
    
    INSERT INTO customers (customer_key, gender, customer_name, city,state_code, state_name, zip_code,country, continent, birthday)
SELECT CAST(CustomerKey AS UNSIGNED),Gender,Name,City,`State Code`,State,`Zip Code`,Country,Continent,STR_TO_DATE(NULLIF(Birthday, ''), '%m/%d/%Y')FROM raw_customers;
    
DESCRIBE raw_customers;

   INSERT INTO products (product_key,product_name,brand,color,unit_cost_usd,unit_price_usd,subcategory_key,subcategory,category_key,category)
SELECT CAST(ProductKey AS UNSIGNED),`Product Name`,Brand,Color,CAST(REPLACE(REPLACE(TRIM(`Unit Cost USD`), '$', ''), ',', '') AS DECIMAL(12,2)),CAST(REPLACE(REPLACE(TRIM(`Unit Price USD`), '$', ''), ',', '') AS DECIMAL(12,2)),
`SubcategoryKey`,Subcategory,`CategoryKey`,Category FROM raw_products;


SELECT * FROM products;
INSERT INTO stores (store_key,country,state_name,square_meters,open_date)SELECT CAST(StoreKey AS UNSIGNED),Country,State,CAST(`Square Meters` AS UNSIGNED),STR_TO_DATE(NULLIF(TRIM(`Open Date`), ''), '%m/%d/%Y')
FROM raw_stores;
SELECT * FROM stores;
INSERT INTO exchange_rates (rate_date,currency_code,exchange_rate)SELECT STR_TO_DATE(NULLIF(TRIM(`Date`), ''), '%m/%d/%Y'),TRIM(Currency),CAST(Exchange AS DECIMAL(18,8))
FROM raw_exchange_rates;
SELECT * FROM exchange_rates;
INSERT INTO sales (order_number,line_item,order_date,delivery_date,customer_key,store_key,product_key,quantity,currency_code)
SELECT CAST(`Order Number` AS UNSIGNED),CAST(`Line Item` AS UNSIGNED),STR_TO_DATE(NULLIF(TRIM(`Order Date`), ''), '%m/%d/%Y'),STR_TO_DATE(NULLIF(TRIM(`Delivery Date`), ''), '%m/%d/%Y'),
CAST(CustomerKey AS UNSIGNED),CAST(StoreKey AS UNSIGNED),CAST(ProductKey AS UNSIGNED),CAST(Quantity AS UNSIGNED),TRIM(`Currency Code`)
FROM raw_sales;
SELECT * FROM sales;

SELECT 'Customers' AS table_name, COUNT(*) AS total FROM customers
UNION ALL
SELECT 'Products', COUNT(*) FROM products
UNION ALL
SELECT 'Stores', COUNT(*) FROM stores
UNION ALL
SELECT 'Exchange Rates', COUNT(*) FROM exchange_rates
UNION ALL
SELECT 'Sales', COUNT(*) FROM sales;
SELECT * FROM stores WHERE store_key = 0;
INSERT INTO stores (store_key, country, state_name, square_meters, open_date)SELECT 0, 'Online', 'Online', NULL, 
'2010-01-01'WHERE NOT EXISTS (SELECT 1 FROM stores WHERE store_key = 0);SELECT COUNT(*) AS unmatched_stores FROM sales s LEFT JOIN stores st ON s.store_key = st.store_key WHERE st.store_key IS NULL;

ALTER TABLE sales ADD CONSTRAINT fk_sales_product FOREIGN KEY (product_key)REFERENCES products(product_key);
ALTER TABLE sales ADD CONSTRAINT fk_sales_exchange FOREIGN KEY (order_date, currency_code) REFERENCES exchange_rates(rate_date, currency_code);
SHOW CREATE TABLE sales;
SELECT s.store_key, COUNT(*) AS sales_count FROM sales s LEFT JOIN stores st ON s.store_key = st.store_key WHERE st.store_key IS NULL GROUP BY s.store_key;
SELECT * FROM stores WHERE store_key = 0;
SELECT COUNT(*) AS unmatched_stores FROM sales s LEFT JOIN stores st ON s.store_key = st.store_key WHERE st.store_key IS NULL;
ALTER TABLE sales ADD CONSTRAINT fk_sales_store FOREIGN KEY (store_key)REFERENCES stores(store_key);
SELECT COUNT(*) FROM raw_customers_full;
SELECT s.order_number,s.customer_key,c.customer_name,s.quantity FROM sales s LEFT JOIN customers c ON s.customer_key = c.customer_key LIMIT 10;
SELECT COUNT(*) AS missing_customers
FROM sales s LEFT JOIN customers c ON s.customer_key = c.customer_key WHERE c.customer_key IS NULL;
SELECT COUNT(DISTINCT s.customer_key) AS missing_customer_ids FROM sales s LEFT JOIN customers c ON s.customer_key = c.customer_key WHERE c.customer_key IS NULL AND s.customer_key IS NOT NULL;
INSERT INTO customers (customer_key) SELECT DISTINCT s.customer_key FROM sales s LEFT JOIN customers c ON s.customer_key = c.customer_key WHERE c.customer_key IS NULL AND s.customer_key IS NOT NULL;
  SELECT COUNT(*) AS unmatched_sales FROM sales s LEFT JOIN customers c ON s.customer_key = c.customer_key WHERE c.customer_key IS NULL AND s.customer_key IS NOT NULL;
  ALTER TABLE sales ADD CONSTRAINT fk_sales_customer FOREIGN KEY (customer_key) REFERENCES customers(customer_key);


-- Query 1 — Total orders
SELECT COUNT(DISTINCT order_number) AS total_orders FROM sales;

-- Query 2 — Total units sold
SELECT SUM(quantity) AS total_units_sold FROM sales;
    
-- Query 3 — Estimated total revenue in USD
SELECT ROUND(SUM(s.quantity * p.unit_price_usd), 2)AS estimated_revenue_usd FROM sales s JOIN products p ON s.product_key = p.product_key;

-- Query 4 — Best-selling categories
-- Which product categories sold the most units?
SELECT p.category,SUM(s.quantity) AS units_sold FROM sales s JOIN products p ON s.product_key = p.product_key GROUP BY p.category ORDER BY units_sold DESC;

-- Query 5 — Monthly revenue
-- How does estimated monthly revenue change?
SELECT YEAR(s.order_date) AS sales_year,MONTH(s.order_date) AS sales_month,ROUND(SUM(s.quantity * p.unit_price_usd), 2)AS estimated_revenue_usd FROM sales s JOIN products p ON s.product_key = p.product_key
GROUP BY YEAR(s.order_date), MONTH(s.order_date)ORDER BY sales_year, sales_month;

-- Query 6 — Top 10 products
-- Which 10 products sold the most units?
SELECT p.product_name,SUM(s.quantity) AS units_sold FROM sales s JOIN products p ON s.product_key = p.product_key GROUP BY p.product_key, p.product_name ORDER BY units_sold DESC
LIMIT 10;

-- Query 7 — Revenue by brand
-- Which brands generate the highest estimated revenue?
SELECT p.brand,ROUND(SUM(s.quantity * p.unit_price_usd), 2)AS estimated_revenue_usd FROM sales s JOIN products p ON s.product_key = p.product_key GROUP BY p.brand
ORDER BY estimated_revenue_usd DESC;

-- Query 8 — Online and physical store orders
-- How many orders include online or physical store sales?
SELECT CASE WHEN st.store_key = 0 THEN 'Online'ELSE 'Physical Store'END AS sales_channel,COUNT(DISTINCT s.order_number) AS total_orders
FROM sales s JOIN stores st ON s.store_key = st.store_key GROUP BY sales_channel;

-- Query 9 — Sales by country
-- Which physical store countries generate the most estimated revenue?
SELECT st.country,ROUND(SUM(s.quantity * p.unit_price_usd), 2)AS estimated_revenue_usd FROM sales s JOIN stores st ON s.store_key = st.store_key JOIN products p ON s.product_key = p.product_key
WHERE st.store_key <> 0 GROUP BY st.country ORDER BY estimated_revenue_usd DESC;

-- Query 10 — Delivery performance
-- What is the average delivery time for each country?
SELECT st.country,ROUND(AVG(DATEDIFF(s.delivery_date, s.order_date)), 2)AS avg_delivery_days FROM sales s JOIN stores st ON s.store_key = st.store_key
WHERE s.delivery_date IS NOT NULL AND s.delivery_date >= s.order_date GROUP BY st.country ORDER BY avg_delivery_days DESC;

-- Query 11 — Estimated profit by category
-- Which categories generate the highest estimated gross profit?
SELECT p.category, ROUND(SUM(s.quantity * (p.unit_price_usd - p.unit_cost_usd)),2) AS estimated_gross_profit_usd FROM sales s JOIN products p ON s.product_key = p.product_key
GROUP BY p.category ORDER BY estimated_gross_profit_usd DESC;

-- Query 12 — Order value classification
-- How many orders fall into each estimated value group?
WITH order_values AS (SELECT s.order_number,SUM(s.quantity * p.unit_price_usd) AS order_value FROM sales s JOIN products p ON s.product_key = p.product_key GROUP BY s.order_number)
SELECT CASE WHEN order_value >= 1000 THEN 'High'WHEN order_value >= 100 THEN 'Medium'ELSE 'Low'END AS order_value_group,COUNT(*) AS total_orders FROM order_values GROUP BY order_value_group;

-- Query 13 — Top 5 customers by estimated spending
-- Which customers have the highest estimated spending?
SELECT c.customer_key,c.customer_name,ROUND(SUM(s.quantity * p.unit_price_usd), 2)AS estimated_spending_usd FROM sales s JOIN customers c ON s.customer_key = c.customer_key
JOIN products p ON s.product_key = p.product_key GROUP BY c.customer_key, c.customer_name ORDER BY estimated_spending_usd DESC LIMIT 5;

-- Query 14 — Annual sales growth
-- How has estimated annual revenue changed?
WITH yearly_sales AS (SELECT YEAR(s.order_date) AS sales_year,SUM(s.quantity * p.unit_price_usd) AS revenue FROM sales s JOIN products p ON s.product_key = p.product_key
GROUP BY YEAR(s.order_date))SELECT sales_year,ROUND(revenue, 2) AS estimated_revenue_usd,ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY sales_year))/ NULLIF(LAG(revenue) OVER (ORDER BY sales_year), 0),2
) AS growth_percent FROM yearly_sales ORDER BY sales_year;

-- Query 15 — Most profitable products
-- Which 10 products generate the highest estimated gross profit?
SELECT p.product_name,ROUND(SUM(s.quantity * (p.unit_price_usd - p.unit_cost_usd)),2) AS estimated_gross_profit_usd FROM sales s JOIN products p ON s.product_key = p.product_key
GROUP BY p.product_key, p.product_name ORDER BY estimated_gross_profit_usd DESC LIMIT 10;

-- 1. Highest revenue category
SELECT p.category,ROUND(SUM(s.quantity * p.unit_price_usd), 2) AS revenue FROM sales s JOIN products p ON s.product_key = p.product_key GROUP BY p.category
ORDER BY revenue DESC;

-- 2. Best selling product
SELECT p.product_name, SUM(s.quantity) AS units_sold FROM sales s JOIN products p ON s.product_key = p.product_key GROUP BY p.product_key, p.product_name ORDER BY units_sold DESC
LIMIT 5;

-- 3. Highest revenue brand
SELECT p.brand,ROUND(SUM(s.quantity * p.unit_price_usd), 2) AS revenue FROM sales s JOIN products p ON s.product_key = p.product_key GROUP BY p.brand ORDER BY revenue DESC
LIMIT 5;

-- 4. Annual revenue
SELECT YEAR(s.order_date) AS sales_year,ROUND(SUM(s.quantity * p.unit_price_usd), 2) AS revenue FROM sales s JOIN products p ON s.product_key = p.product_key GROUP BY YEAR(s.order_date)
ORDER BY sales_year;

-- 5. Online vs physical store revenue
SELECT CASE WHEN s.store_key = 0 THEN 'Online'ELSE 'Physical Store' END AS channel,ROUND(SUM(s.quantity * p.unit_price_usd), 2) AS revenue
FROM sales s JOIN products p ON s.product_key = p.product_key GROUP BY channel;


