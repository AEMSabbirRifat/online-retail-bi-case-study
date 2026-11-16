-- 05 Each month: revenue from customers in their first month on file versus customers seen before.
-- December 2010 is the first month of the file, so "new" cannot be told apart from "existing" there.
SELECT strftime(date_trunc('month', l.invoice_ts), '%Y-%m')                 AS month,
       strftime(date_trunc('month', l.invoice_ts), '%b %Y')                 AS month_label,
       round(sum(CASE WHEN date_trunc('month', l.invoice_ts) = c.first_month THEN l.amount ELSE 0 END)) AS revenue_first_month_customers,
       round(sum(CASE WHEN date_trunc('month', l.invoice_ts) > c.first_month THEN l.amount ELSE 0 END)) AS revenue_returning_customers,
       count(DISTINCT CASE WHEN date_trunc('month', l.invoice_ts) = c.first_month THEN l.customer_key END) AS first_month_customers,
       count(DISTINCT CASE WHEN date_trunc('month', l.invoice_ts) > c.first_month THEN l.customer_key END) AS returning_customers,
       round(100.0 * sum(CASE WHEN date_trunc('month', l.invoice_ts) > c.first_month THEN l.amount ELSE 0 END) / sum(l.amount), 1) AS pct_revenue_returning
FROM lines l
JOIN customers c USING (customer_key)
WHERE l.is_product
GROUP BY ALL
ORDER BY month;
