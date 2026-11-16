-- 03 How concentrated is revenue? Customers ranked from largest to smallest.
WITH ranked AS (
  SELECT revenue,
         row_number() OVER (ORDER BY revenue DESC) AS rnk,
         count(*) OVER ()                          AS n,
         sum(revenue) OVER ()                      AS total
  FROM customers
),
cuts(pct_of_customers) AS (VALUES (1), (2), (5), (10), (20), (30), (40), (50), (60), (70), (80), (90), (100))
SELECT c.pct_of_customers,
       count(*)                                    AS customers,
       round(sum(r.revenue))                       AS revenue,
       round(100.0 * sum(r.revenue) / any_value(r.total), 1) AS pct_of_revenue
FROM cuts c
JOIN ranked r ON r.rnk <= round(r.n * c.pct_of_customers / 100.0)
GROUP BY c.pct_of_customers
ORDER BY c.pct_of_customers;
