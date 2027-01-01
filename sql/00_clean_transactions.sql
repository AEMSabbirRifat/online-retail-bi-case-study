-- 00 Build the analysis tables from the raw invoice lines.
-- Input: data/online_retail_part1-3.csv.gz (UCI "Online Retail", one row per invoice line).
-- Customer numbers are used only to group lines; no customer number is written to any result.
CREATE OR REPLACE TABLE lines AS
SELECT
  InvoiceNo                                             AS invoice_no,
  upper(StockCode)                                      AS stock_code,      -- some codes appear in upper and lower case: one product
  CAST(Quantity AS INTEGER)                             AS quantity,
  CAST(UnitPrice AS DOUBLE)                             AS unit_price,
  CAST(round(CAST(Quantity AS INTEGER) * CAST(UnitPrice AS DOUBLE), 2) AS DECIMAL(18,2)) AS amount,  -- pounds, to the penny, so sums are exact; negative on cancellations
  coalesce(try_strptime(InvoiceDate, '%m/%d/%Y %H:%M'),
           try_strptime(InvoiceDate, '%Y-%m-%d %H:%M:%S'))                  AS invoice_ts,
  nullif(regexp_replace(CustomerID, '\.0$', ''), '')    AS customer_key,    -- empty when the sale was not tied to an account
  CASE WHEN Country = 'EIRE' THEN 'Ireland' ELSE Country END                AS country,
  InvoiceNo LIKE 'C%'                                   AS is_cancellation,
  regexp_matches(StockCode, '^[0-9]{5}')                AS is_product       -- false for postage, fees, manual adjustments, bad debt
FROM read_csv('data/online_retail_part*.csv.gz', header = true, all_varchar = true);

-- Product revenue net of cancellations is the measure used everywhere below.
-- One row per identified customer for the whole period (1 Dec 2010 to 9 Dec 2011).
CREATE OR REPLACE TABLE customers AS
WITH home AS (   -- a few accounts ship to more than one country: use the one with the most invoice lines
  SELECT customer_key, country
  FROM (SELECT customer_key, country,
               row_number() OVER (PARTITION BY customer_key ORDER BY count(*) DESC, country) AS pick
        FROM lines WHERE customer_key IS NOT NULL AND is_product GROUP BY customer_key, country)
  WHERE pick = 1
),
base AS (
  SELECT customer_key,
         min(date_trunc('month', invoice_ts))                                AS first_month,
         count(DISTINCT CASE WHEN NOT is_cancellation THEN invoice_no END)   AS orders,
         sum(amount)                                                         AS revenue
  FROM lines
  WHERE customer_key IS NOT NULL AND is_product
  GROUP BY customer_key
)
SELECT base.*, home.country,
       CASE WHEN revenue < 250   THEN 1 WHEN revenue < 1000  THEN 2
            WHEN revenue < 5000  THEN 3 WHEN revenue < 20000 THEN 4 ELSE 5 END AS tier_order,
       CASE WHEN revenue < 250   THEN 'Under £250'       WHEN revenue < 1000  THEN '£250 to £999'
            WHEN revenue < 5000  THEN '£1,000 to £4,999' WHEN revenue < 20000 THEN '£5,000 to £19,999'
            ELSE '£20,000 and more' END                                        AS tier
FROM base
JOIN home USING (customer_key)
WHERE revenue > 0 AND orders > 0;   -- drops accounts whose only activity was a cancelled order
