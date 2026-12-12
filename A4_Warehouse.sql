-- Oracle | Requires original populated PUR tables. Creates new tables. Check unit_price for zeros first.

-- Build and populate dimensions
CREATE TABLE dim_customer (
    customer_key NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id  INTEGER NOT NULL UNIQUE,
    full_name    VARCHAR2(101),
    city         VARCHAR2(40),
    country      VARCHAR2(50),
    region       VARCHAR2(10)
);

INSERT INTO dim_customer (customer_id, full_name, city, country, region)
SELECT customer_id, TRIM(TRIM(first_name) || ' ' || TRIM(last_name)),
       city, country, UPPER(TRIM(region))
FROM pur_customer;

CREATE TABLE dim_product (
    product_key   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id    INTEGER NOT NULL UNIQUE,
    product_name  VARCHAR2(100),
    standard_cost NUMBER(10,2),
    list_price    NUMBER(10,2)
);

INSERT INTO dim_product (product_id, product_name, standard_cost, list_price)
SELECT product_id, product_name, standard_cost, list_price
FROM pur_product;

CREATE TABLE dim_date (
    date_key     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sales_date   DATE NOT NULL UNIQUE,
    day_of_week  VARCHAR2(9),
    month_num    NUMBER(2),
    quarter_num  NUMBER(1),
    year_num     NUMBER(4)
);

INSERT INTO dim_date (sales_date, day_of_week, month_num, quarter_num, year_num)
SELECT sale_day,
       TO_CHAR(sale_day, 'FMDay', 'NLS_DATE_LANGUAGE=English'),
       EXTRACT(MONTH FROM sale_day),
       TO_NUMBER(TO_CHAR(sale_day, 'Q')),
       EXTRACT(YEAR FROM sale_day)
FROM (SELECT DISTINCT TRUNC(sales_date) AS sale_day FROM pur_sales);

-- Dimension counts
SELECT 'DIM_CUSTOMER' AS table_name, COUNT(*) AS row_count FROM dim_customer;

SELECT 'DIM_PRODUCT', COUNT(*) FROM dim_product;

SELECT 'DIM_DATE', COUNT(*) FROM dim_date;

-- Staging table (persistent despite its name)
CREATE TABLE temp_sales_fact AS
SELECT sales_id,
       order_id,
       product_id,
       customer_id,
       sales_date,
       unit_price,
       ROUND(total_amount / unit_price, 2) AS quantity,
       total_amount
FROM pur_sales;

-- Build sales fact table and add constraints
CREATE TABLE fact_sales AS
SELECT s.sales_id,
       s.order_id,
       p.product_key,
       c.customer_key,
       d.date_key,
       s.unit_price,
       s.quantity,
       s.total_amount
FROM temp_sales_fact s
JOIN dim_product p  ON s.product_id = p.product_id
JOIN dim_customer c ON s.customer_id = c.customer_id
JOIN dim_date d     ON TRUNC(s.sales_date) = d.sales_date;

ALTER TABLE fact_sales ADD (
    CONSTRAINT fact_sales_pk PRIMARY KEY (sales_id),
    CONSTRAINT fact_sales_product_fk
        FOREIGN KEY (product_key) REFERENCES dim_product (product_key),
    CONSTRAINT fact_sales_customer_fk
        FOREIGN KEY (customer_key) REFERENCES dim_customer (customer_key),
    CONSTRAINT fact_sales_date_fk
        FOREIGN KEY (date_key) REFERENCES dim_date (date_key)
);

-- Compare source and warehouse
SELECT COUNT(*) AS source_rows,
       SUM(total_amount) AS source_revenue
FROM pur_sales;

SELECT COUNT(*) AS fact_rows,
       SUM(total_amount) AS fact_revenue
FROM fact_sales;

-- Check unmatched dimensions
SELECT COUNT(*) AS rows_missing_a_dimension
FROM fact_sales f
LEFT JOIN dim_customer c ON c.customer_key = f.customer_key
LEFT JOIN dim_product  p ON p.product_key = f.product_key
LEFT JOIN dim_date     d ON d.date_key = f.date_key
WHERE c.customer_key IS NULL OR p.product_key IS NULL OR d.date_key IS NULL;

-- Source Midwest total and warehouse comparison
SELECT SUM(s.total_amount) AS source_midwest_revenue
FROM pur_sales s
JOIN pur_customer c ON s.customer_id = c.customer_id
WHERE c.region = 'MIDWEST';

-- Warehouse
SELECT SUM(f.total_amount) AS warehouse_midwest_revenue
FROM fact_sales f
JOIN dim_customer c ON f.customer_key = c.customer_key
WHERE c.region = 'MIDWEST';

-- Inspect region spellings
SELECT '[' || c.region || ']' AS original_region,
       COUNT(*) AS sale_rows, SUM(s.total_amount) AS revenue
FROM pur_sales s
JOIN pur_customer c ON c.customer_id = s.customer_id
WHERE UPPER(TRIM(c.region)) = 'MIDWEST'
GROUP BY c.region
ORDER BY c.region;
