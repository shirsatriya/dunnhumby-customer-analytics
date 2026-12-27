USE WAREHOUSE COMPUTE_WH;
USE SCHEMA DUNNHUMBY.RAW;

SELECT p.department, h.income_desc,
       ROUND(SUM(f.net_sales_value)) AS net_sales
FROM fact_transactions f
JOIN dim_product   p ON f.product_id    = p.product_id
JOIN dim_household h ON f.household_key = h.household_key
WHERE h.has_demographics = 1
GROUP BY p.department, h.income_desc
ORDER BY p.department, net_sales DESC;
