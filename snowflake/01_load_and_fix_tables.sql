USE WAREHOUSE COMPUTE_WH;
USE SCHEMA DUNNHUMBY.RAW;
SELECT 'fact' t, COUNT(*) n FROM fact_transactions
UNION ALL SELECT 'household', COUNT(*) FROM dim_household
UNION ALL SELECT 'product', COUNT(*) FROM dim_product
UNION ALL SELECT 'date', COUNT(*) FROM dim_date;
SELECT ROUND(SUM(net_sales_value)) AS total_net_sales FROM fact_transactions;
