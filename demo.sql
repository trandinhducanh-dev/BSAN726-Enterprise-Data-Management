-- SQLite. Run as a single read-only statement.
-- Fictional transactions demonstrate how a join can inflate sales.
WITH sales (sale_id, amount) AS (
    SELECT 101, 80
    UNION ALL SELECT 102, 80
    UNION ALL SELECT 103, 40
),
contacts (sale_id, employee_id) AS (
    SELECT 101, 1
    UNION ALL SELECT 101, 2
    UNION ALL SELECT 102, 3
    UNION ALL SELECT 103, 4
),
joined_sales AS (
    SELECT s.sale_id, s.amount, c.employee_id
    FROM sales s JOIN contacts c ON c.sale_id = s.sale_id
),
one_per_sale AS (
    SELECT DISTINCT sale_id, amount FROM joined_sales
)
SELECT (SELECT SUM(amount) FROM joined_sales) AS joined_total,
       (SELECT SUM(DISTINCT amount) FROM joined_sales) AS unique_prices,
       (SELECT SUM(amount) FROM one_per_sale) AS correct_total;
