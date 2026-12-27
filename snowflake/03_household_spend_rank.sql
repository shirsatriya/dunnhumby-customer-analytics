USE WAREHOUSE COMPUTE_WH;
USE SCHEMA DUNNHUMBY.RAW;

WITH hh AS (
  SELECT household_key, SUM(net_sales_value) AS spend
  FROM fact_transactions
  GROUP BY household_key
)
SELECT household_key,
       ROUND(spend) AS spend,
       RANK() OVER (ORDER BY spend DESC) AS spend_rank,
       ROUND(100 * spend / SUM(spend) OVER (), 2) AS pct_of_total
FROM hh
ORDER BY spend_rank
LIMIT 20;
