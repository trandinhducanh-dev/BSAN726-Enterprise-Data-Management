-- Oracle | Count each sale once per manager.
-- Contact rows may repeat a sale. Compare the two totals before reporting.
WITH manager_sales AS (
    SELECT p.manager, c.sales_id, COUNT(*) AS contacts
    FROM pur_sales_contact c
    JOIN pur_salesperson p ON p.salesperson_id = c.salesperson_id
    GROUP BY p.manager, c.sales_id
)
SELECT m.manager,
       SUM(s.total_amount * m.contacts) AS total_by_contact,
       SUM(s.total_amount) AS total_by_sale,
       SUM(s.total_amount * (m.contacts - 1)) AS excess
FROM manager_sales m
JOIN pur_sales s ON s.sales_id = m.sales_id
GROUP BY m.manager
ORDER BY m.manager;
