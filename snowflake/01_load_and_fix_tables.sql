USE WAREHOUSE COMPUTE_WH;
USE SCHEMA DUNNHUMBY.RAW;

-- 1. Row-count and total check after loading the four CSVs
SELECT 'fact' t, COUNT(*) n FROM fact_transactions
UNION ALL SELECT 'household', COUNT(*) FROM dim_household
UNION ALL SELECT 'product', COUNT(*) FROM dim_product
UNION ALL SELECT 'date', COUNT(*) FROM dim_date;

SELECT ROUND(SUM(net_sales_value)) AS total_net_sales FROM fact_transactions;

-- 2. dim_household loaded with generic column names (C1..C8) and the header as row 1.
--    Rebuilt with proper names. Already applied; kept as a record of the fix.
CREATE OR REPLACE TABLE dim_household_clean AS
SELECT TRY_TO_NUMBER(C1) AS household_key,
       C2 AS age_desc,
       C3 AS income_desc,
       C4 AS homeowner_desc,
       C5 AS hh_comp_desc,
       C6 AS household_size_desc,
       C7 AS kid_category_desc,
       TRY_TO_NUMBER(C8) AS has_demographics
FROM dim_household
WHERE C1 <> 'household_key';

DROP TABLE dim_household;
ALTER TABLE dim_household_clean RENAME TO dim_household;
