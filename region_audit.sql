-- Oracle | Compare exact and standardized matches without editing the source.
WITH regional_sales AS (
    SELECT c.region AS raw_region, UPPER(TRIM(c.region)) AS region_key,
           s.total_amount
    FROM pur_customer c
    JOIN pur_sales s ON s.customer_id = c.customer_id
)
SELECT region_key,
       COUNT(*) AS line_count,
       SUM(CASE WHEN raw_region = region_key THEN total_amount ELSE 0 END) AS exact_revenue,
       SUM(total_amount) AS normalized_revenue
FROM regional_sales
WHERE region_key IS NOT NULL
GROUP BY region_key
ORDER BY region_key;
