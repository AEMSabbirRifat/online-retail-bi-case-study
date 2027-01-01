-- 02 How does revenue move through the year? Zero-price stock entries are not counted as orders.
SELECT strftime(date_trunc('month', invoice_ts), '%Y-%m')                   AS month,
       strftime(date_trunc('month', invoice_ts), '%b %Y')                   AS month_label,
       round(sum(amount))                                                   AS revenue,
       count(DISTINCT CASE WHEN NOT is_cancellation AND quantity > 0 AND unit_price > 0 THEN invoice_no END) AS orders,
       count(DISTINCT customer_key)                                         AS active_customers,
       date_trunc('month', invoice_ts) = DATE '2011-12-01'                  AS partial_month   -- data ends 9 Dec 2011
FROM lines
WHERE is_product
GROUP BY ALL
ORDER BY month;
