-- 01 What is in the file? Orders need at least one line with a real sale: zero-price stock entries are not orders.
SELECT count(*)                                                             AS invoice_lines,
       count(DISTINCT CASE WHEN NOT is_cancellation AND quantity > 0 AND unit_price > 0 THEN invoice_no END) AS orders,
       count(DISTINCT customer_key)                                         AS customer_accounts,
       count(DISTINCT CASE WHEN is_product THEN stock_code END)             AS products,
       count(DISTINCT country)                                              AS countries,
       CAST(min(invoice_ts) AS DATE)                                        AS first_day,
       CAST(max(invoice_ts) AS DATE)                                        AS last_day,
       round(sum(CASE WHEN is_product THEN amount END))                     AS product_revenue_net,
       round(sum(CASE WHEN is_product AND customer_key IS NOT NULL THEN amount END)) AS revenue_with_account,
       round(100.0 * sum(CASE WHEN is_product AND customer_key IS NULL THEN amount END)
                   / sum(CASE WHEN is_product THEN amount END), 1)          AS pct_revenue_without_account,
       round(-sum(CASE WHEN is_product AND is_cancellation THEN amount END)) AS cancelled_value,
       round(-100.0 * sum(CASE WHEN is_product AND is_cancellation THEN amount END)
                    / sum(CASE WHEN is_product AND NOT is_cancellation THEN amount END), 1) AS pct_of_sales_cancelled,
       (SELECT count(*) - (SELECT count(*) FROM (SELECT DISTINCT * FROM read_csv('data/online_retail_part*.csv.gz', header = true, all_varchar = true)))
        FROM read_csv('data/online_retail_part*.csv.gz', header = true, all_varchar = true)) AS exact_duplicate_rows   -- kept in the analysis
FROM lines;
