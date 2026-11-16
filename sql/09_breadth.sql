-- 09 What breadth delivered: revenue by how many customer accounts a market has, and by product rank.
WITH per_country AS (
  SELECT country, count(*) AS customers, sum(revenue) AS revenue,
         sum(CASE WHEN tier_order = 5 THEN revenue ELSE 0 END) AS revenue_from_20k_accounts
  FROM customers WHERE country <> 'Unspecified' GROUP BY country   -- 'Unspecified' is not a market
),
markets AS (
  SELECT CASE WHEN country = 'United Kingdom' THEN 1 WHEN customers >= 50 THEN 2 WHEN customers >= 10 THEN 3 ELSE 4 END AS sort_order,
         CASE WHEN country = 'United Kingdom' THEN 'United Kingdom'
              WHEN customers >= 50 THEN 'Export markets with 50+ customers'
              WHEN customers >= 10 THEN 'Export markets with 10 to 49 customers'
              ELSE 'Export markets with under 10 customers' END AS item,
         count(*) AS units, sum(customers) AS customers, sum(revenue) AS revenue, sum(revenue_from_20k_accounts) AS revenue_from_20k_accounts
  FROM per_country GROUP BY 1, 2
),
products AS (
  SELECT stock_code, sum(amount) AS revenue, row_number() OVER (ORDER BY sum(amount) DESC) AS rnk, count(*) OVER () AS n
  FROM lines WHERE is_product GROUP BY stock_code
),
catalogue AS (
  SELECT CASE WHEN rnk <= n * 0.1 THEN 1 WHEN rnk <= n * 0.2 THEN 2 WHEN rnk <= n * 0.5 THEN 3 ELSE 4 END AS sort_order,
         CASE WHEN rnk <= n * 0.1 THEN 'Top 10% of products' WHEN rnk <= n * 0.2 THEN 'Next 10% of products'
              WHEN rnk <= n * 0.5 THEN 'Next 30% of products' ELSE 'Bottom half of products' END AS item,
         count(*) AS units, sum(revenue) AS revenue
  FROM products GROUP BY 1, 2
)
SELECT 'Markets' AS dimension, sort_order, item, units, customers, round(revenue) AS revenue,
       round(100.0 * revenue / sum(revenue) OVER (), 1) AS pct_of_revenue,
       round(100.0 * revenue_from_20k_accounts / revenue, 1) AS pct_from_20k_accounts
FROM markets
UNION ALL
SELECT 'Products', sort_order, item, units, NULL, round(revenue),
       round(100.0 * revenue / sum(revenue) OVER (), 1), NULL
FROM catalogue
ORDER BY dimension, sort_order;
