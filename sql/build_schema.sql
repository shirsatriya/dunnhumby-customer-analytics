-- DIM_Date
CREATE TABLE dim_date AS
SELECT DISTINCT
    date AS date_key,
    CAST(strftime('%w', date) AS INTEGER) AS day_of_week,
    strftime('%Y-%m', date) AS year_month,
    CASE WHEN strftime('%w', date) IN ('0','6') THEN 1 ELSE 0 END AS is_weekend
FROM stg_transactions;

-- DIM_Household
CREATE TABLE dim_household AS
SELECT
    t.household_key,
    d.AGE_DESC, d.INCOME_DESC, d.HOMEOWNER_DESC, d.HH_COMP_DESC,
    d.HOUSEHOLD_SIZE_DESC, d.KID_CATEGORY_DESC,
    CASE WHEN d.household_key IS NULL THEN 0 ELSE 1 END AS has_demographics
FROM (SELECT DISTINCT household_key FROM stg_transactions) t
LEFT JOIN stg_demographics d ON t.household_key = d.household_key;

-- DIM_Product
CREATE TABLE dim_product AS
SELECT PRODUCT_ID AS product_id, DEPARTMENT, COMMODITY_DESC, SUB_COMMODITY_DESC, BRAND, MANUFACTURER
FROM stg_product;

-- FACT_Transactions
CREATE TABLE fact_transactions AS
SELECT
    household_key,
    PRODUCT_ID AS product_id,
    STORE_ID AS store_id,
    BASKET_ID AS basket_id,
    date AS date_key,
    QUANTITY AS quantity,
    net_sales_value
FROM stg_transactions;