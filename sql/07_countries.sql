-- 07 Where do customers sit? Countries with fewer than 3 customer accounts are grouped.
WITH per_country AS (
  SELECT country,
         count(*)                       AS customers,
         sum(revenue)                   AS revenue,
         sum(orders)                    AS orders,
         max(revenue)                   AS largest_account
  FROM customers
  GROUP BY country
),
grouped AS (
  SELECT CASE WHEN customers >= 3 THEN country ELSE 'Other countries (1 or 2 accounts each)' END AS country,
         count(*) AS countries, sum(customers) AS customers, sum(revenue) AS revenue, sum(orders) AS orders,
         CASE WHEN count(*) = 1 THEN max(largest_account) END AS largest_account
  FROM per_country
  GROUP BY 1
)
SELECT country, countries, customers,
       round(revenue)                                              AS revenue,
       round(100.0 * revenue / sum(revenue) OVER (), 1)            AS pct_of_revenue,
       round(revenue / customers)                                  AS revenue_per_customer,
       round(1.0 * orders / customers, 1)                          AS orders_per_customer,
       round(100.0 * largest_account / revenue, 1)                 AS pct_from_largest_account
FROM grouped
ORDER BY revenue DESC;
