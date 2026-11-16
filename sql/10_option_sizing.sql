-- 10 Size of the three options, at rates observed in the file.
WITH order_values AS (
  SELECT customer_key, invoice_no, sum(amount) AS order_value
  FROM lines
  WHERE is_product AND NOT is_cancellation AND customer_key IS NOT NULL AND quantity > 0
  GROUP BY ALL
),
typical AS (SELECT customer_key, median(order_value) AS typical_order FROM order_values GROUP BY 1),
c AS (SELECT * FROM customers JOIN typical USING (customer_key)),
total AS (SELECT sum(revenue) AS revenue FROM customers)
SELECT 'A' AS option, 'Key accounts (£20,000 and more)' AS customer_group,
       count(*) AS customers, round(sum(revenue)) AS revenue_today,
       round(100.0 * sum(revenue) / (SELECT revenue FROM total), 1) AS pct_of_revenue,
       'Revenue at stake if one in ten of these accounts left' AS sizing_basis,
       round(0.1 * sum(revenue)) AS sized_effect
FROM c WHERE tier_order = 5
UNION ALL
SELECT 'B', 'Mid-tier accounts (£1,000 to £4,999)', count(*), round(sum(revenue)),
       round(100.0 * sum(revenue) / (SELECT revenue FROM total), 1),
       'One more order a year from each account, at its own typical order value',
       round(sum(typical_order))
FROM c WHERE tier_order = 3
UNION ALL
SELECT 'C', 'One-order customers', count(*), round(sum(revenue)),
       round(100.0 * sum(revenue) / (SELECT revenue FROM total), 1),
       'A second order from one in four, at their own first order value',
       round(0.25 * sum(typical_order))
FROM c WHERE orders = 1
ORDER BY option;
