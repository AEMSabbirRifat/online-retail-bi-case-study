-- 08 How often do customers order in the period?
SELECT CASE WHEN orders = 1 THEN 1 WHEN orders <= 3 THEN 2 WHEN orders <= 9 THEN 3 WHEN orders <= 24 THEN 4 ELSE 5 END AS sort_order,
       CASE WHEN orders = 1 THEN '1 order' WHEN orders <= 3 THEN '2 to 3 orders' WHEN orders <= 9 THEN '4 to 9 orders'
            WHEN orders <= 24 THEN '10 to 24 orders' ELSE '25 orders and more' END AS order_frequency,
       count(*)                                                AS customers,
       round(100.0 * count(*) / sum(count(*)) OVER (), 1)      AS pct_of_customers,
       round(sum(revenue))                                     AS revenue,
       round(100.0 * sum(revenue) / sum(sum(revenue)) OVER (), 1) AS pct_of_revenue
FROM customers
GROUP BY 1, 2
ORDER BY 1;
