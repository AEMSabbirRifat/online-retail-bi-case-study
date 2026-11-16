-- 04 Customer tiers by revenue in the period: how many customers, how much revenue.
WITH order_values AS (
  SELECT customer_key, invoice_no, sum(amount) AS order_value
  FROM lines
  WHERE is_product AND NOT is_cancellation AND customer_key IS NOT NULL AND quantity > 0
  GROUP BY ALL
),
per_customer AS (SELECT customer_key, median(order_value) AS typical_order FROM order_values GROUP BY 1)
SELECT c.tier_order, c.tier,
       count(*)                                                AS customers,
       round(100.0 * count(*) / sum(count(*)) OVER (), 1)      AS pct_of_customers,
       round(sum(c.revenue))                                   AS revenue,
       round(100.0 * sum(c.revenue) / sum(sum(c.revenue)) OVER (), 1) AS pct_of_revenue,
       round(avg(c.orders), 1)                                 AS avg_orders,
       round(median(p.typical_order))                          AS median_order_value
FROM customers c
JOIN per_customer p USING (customer_key)
GROUP BY c.tier_order, c.tier
ORDER BY c.tier_order;
