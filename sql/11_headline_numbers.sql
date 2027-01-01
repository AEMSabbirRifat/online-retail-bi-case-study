-- 11 The numbers quoted in the story, in one place.
WITH ranked AS (
  SELECT revenue, tier_order, orders, row_number() OVER (ORDER BY revenue DESC) AS rnk, count(*) OVER () AS n, sum(revenue) OVER () AS total
  FROM customers
),
november AS (   -- the key accounts' share of the peak month itself
  SELECT sum(CASE WHEN c.tier_order = 5 THEN l.amount END) AS key_accounts,
         sum(CASE WHEN c.customer_key IS NOT NULL THEN l.amount END) AS with_account,
         sum(l.amount) AS total
  FROM lines l LEFT JOIN customers c USING (customer_key)
  WHERE l.is_product AND date_trunc('month', l.invoice_ts) = DATE '2011-11-01'
),
deduplicated AS (   -- the same share if exact duplicate rows were removed
  SELECT customer_key, sum(amount) AS revenue
  FROM (SELECT DISTINCT * FROM lines WHERE is_product AND customer_key IS NOT NULL)
  GROUP BY customer_key
  HAVING sum(amount) > 0 AND count(DISTINCT CASE WHEN NOT is_cancellation THEN invoice_no END) > 0
)
SELECT any_value(n)                                                                   AS customers,
       round(any_value(total))                                                        AS revenue_with_account,
       sum(CASE WHEN tier_order = 5 THEN 1 ELSE 0 END)                                AS key_accounts,
       round(100.0 * sum(CASE WHEN tier_order = 5 THEN revenue END) / any_value(total), 1) AS pct_revenue_key_accounts,        -- of revenue tied to a customer account
       (SELECT round(100.0 * sum(CASE WHEN c.tier_order = 5 THEN l.amount END) / sum(l.amount), 1)
        FROM lines l LEFT JOIN customers c USING (customer_key) WHERE l.is_product)   AS pct_all_revenue_key_accounts,    -- of all product revenue
       (SELECT round(100.0 * key_accounts / with_account, 1) FROM november)           AS pct_november_revenue_key_accounts,
       (SELECT round(100.0 * key_accounts / total, 1) FROM november)                  AS pct_november_all_revenue_key_accounts,
       (SELECT round(100.0 * sum(CASE WHEN revenue >= 20000 THEN revenue END) / sum(revenue), 1) FROM deduplicated) AS pct_revenue_key_accounts_no_duplicates,
       round(100.0 * sum(CASE WHEN rnk <= 10 THEN revenue END) / any_value(total), 1) AS pct_revenue_top_10_accounts,
       round(100.0 * sum(CASE WHEN rnk > n / 2 THEN revenue END) / any_value(total), 1) AS pct_revenue_smaller_half,
       sum(CASE WHEN orders = 1 THEN 1 ELSE 0 END)                                    AS one_order_customers,
       round(100.0 * sum(CASE WHEN orders = 1 THEN 1 ELSE 0 END) / any_value(n), 1)   AS pct_one_order_customers,
       round(100.0 * sum(CASE WHEN orders = 1 THEN revenue END) / any_value(total), 1) AS pct_revenue_one_order_customers,
       (SELECT count(DISTINCT country) FROM customers WHERE country NOT IN ('United Kingdom', 'Unspecified')) AS export_markets,                  -- with at least one customer account
       (SELECT count(DISTINCT country) FROM lines WHERE is_product AND country NOT IN ('United Kingdom', 'Unspecified')) AS shipping_markets,   -- including sales without an account
       (SELECT round(100.0 * sum(CASE WHEN country NOT IN ('United Kingdom', 'Unspecified') THEN revenue END) / sum(revenue), 1) FROM customers) AS pct_revenue_export
FROM ranked;
