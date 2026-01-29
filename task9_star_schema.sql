
DROP TABLE IF EXISTS fact_sales CASCADE;
DROP TABLE IF EXISTS dim_customer CASCADE;
DROP TABLE IF EXISTS dim_product CASCADE;
DROP TABLE IF EXISTS dim_region CASCADE;
DROP TABLE IF EXISTS dim_date CASCADE;



CREATE TABLE dim_customer (
    customer_id SERIAL PRIMARY KEY,
    customer_name TEXT,
    segment TEXT
);

CREATE TABLE dim_product (
    product_key SERIAL PRIMARY KEY,
    product_name TEXT,
    category TEXT,
    sub_category TEXT
);

CREATE TABLE dim_region (
    region_id SERIAL PRIMARY KEY,
    region TEXT
);

CREATE TABLE dim_date (
    date_id SERIAL PRIMARY KEY,
    order_date DATE,
    year INT,
    month INT,
    quarter INT
);



CREATE TABLE fact_sales (
    sales_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES dim_customer(customer_id),
    product_key INT REFERENCES dim_product(product_key),
    date_id INT REFERENCES dim_date(date_id),
    region_id INT REFERENCES dim_region(region_id),
    sales NUMERIC
);



INSERT INTO dim_customer (customer_name, segment)
SELECT DISTINCT customer_name, segment
FROM superstore;

INSERT INTO dim_product (product_name, category, sub_category)
SELECT DISTINCT product_name, category, sub_category
FROM superstore;

INSERT INTO dim_region (region)
SELECT DISTINCT region
FROM superstore;

INSERT INTO dim_date (order_date, year, month, quarter)
SELECT
    d.order_date,
    EXTRACT(YEAR FROM d.order_date),
    EXTRACT(MONTH FROM d.order_date),
    EXTRACT(QUARTER FROM d.order_date)
FROM (
    SELECT DISTINCT TO_DATE(order_date, 'DD-MM-YYYY') AS order_date
    FROM superstore
) d;



INSERT INTO fact_sales (
    customer_id,
    product_key,
    date_id,
    region_id,
    sales
)
SELECT DISTINCT ON (s.ctid)
    c.customer_id,
    p.product_key,
    d.date_id,
    r.region_id,
    s.sales
FROM superstore s
JOIN dim_customer c
    ON s.customer_name = c.customer_name
   AND s.segment = c.segment
JOIN dim_product p
    ON s.product_name = p.product_name
   AND s.category = p.category
   AND s.sub_category = p.sub_category
JOIN dim_region r
    ON s.region = r.region
JOIN dim_date d
    ON TO_DATE(s.order_date, 'DD-MM-YYYY') = d.order_date
ORDER BY s.ctid;
SELECT
    r.region,
    SUM(f.sales) AS total_sales
FROM fact_sales f
JOIN dim_region r
    ON f.region_id = r.region_id
GROUP BY r.region
ORDER BY total_sales DESC;
