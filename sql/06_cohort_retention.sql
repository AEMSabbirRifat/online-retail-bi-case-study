-- 06 Of the customers first seen in a month, what share ordered again N months later?
WITH active AS (
  SELECT DISTINCT l.customer_key, date_trunc('month', l.invoice_ts) AS month
  FROM lines l JOIN customers c USING (customer_key)
  WHERE l.is_product AND NOT l.is_cancellation
),
sized AS (SELECT first_month, count(*) AS cohort_size FROM customers GROUP BY 1)
SELECT strftime(c.first_month, '%Y-%m')                    AS cohort,
       strftime(c.first_month, '%b %Y')                    AS cohort_label,
       s.cohort_size,
       datediff('month', c.first_month, a.month)           AS months_later,
       count(DISTINCT a.customer_key)                      AS customers_ordering,
       round(100.0 * count(DISTINCT a.customer_key) / any_value(s.cohort_size), 1) AS pct_ordering
FROM customers c
JOIN active a USING (customer_key)
JOIN sized s USING (first_month)
WHERE a.month > c.first_month
  AND a.month < DATE '2011-12-01'          -- December 2011 is a partial month
  AND c.first_month < DATE '2011-11-01'
GROUP BY c.first_month, s.cohort_size, datediff('month', c.first_month, a.month)
ORDER BY cohort, months_later;
