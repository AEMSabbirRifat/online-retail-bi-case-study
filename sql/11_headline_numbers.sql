-- 11 The numbers quoted in the story, in one place.
WITH ranked AS (
  SELECT revenue, tier_order, orders, row_number() OVER (ORDER BY revenue DESC) AS rnk, count(*) OVER () AS n, sum(revenue) OVER () AS total
  FROM customers
)
SELECT any_value(n)                                                                   AS customers,
       round(any_value(total))                                                        AS revenue_with_account,
       sum(CASE WHEN tier_order = 5 THEN 1 ELSE 0 END)                                AS key_accounts,
       round(100.0 * sum(CASE WHEN tier_order = 5 THEN revenue END) / any_value(total), 1) AS pct_revenue_key_accounts,
       round(100.0 * sum(CASE WHEN rnk <= 10 THEN revenue END) / any_value(total), 1) AS pct_revenue_top_10_accounts,
       round(100.0 * sum(CASE WHEN rnk > n / 2 THEN revenue END) / any_value(total), 1) AS pct_revenue_smaller_half,
       sum(CASE WHEN orders = 1 THEN 1 ELSE 0 END)                                    AS one_order_customers,
       round(100.0 * sum(CASE WHEN orders = 1 THEN 1 ELSE 0 END) / any_value(n), 1)   AS pct_one_order_customers,
       round(100.0 * sum(CASE WHEN orders = 1 THEN revenue END) / any_value(total), 1) AS pct_revenue_one_order_customers,
       (SELECT count(DISTINCT country) FROM customers WHERE country NOT IN ('United Kingdom', 'Unspecified')) AS export_markets,
       (SELECT round(100.0 * sum(CASE WHEN country NOT IN ('United Kingdom', 'Unspecified') THEN revenue END) / sum(revenue), 1) FROM customers) AS pct_revenue_export
FROM ranked;
