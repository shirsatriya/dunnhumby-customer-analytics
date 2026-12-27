# Grocery Retail Customer & Sales Analytics

**Live interactive dashboard:** [Executive Overview on Tableau Public](https://public.tableau.com/app/profile/riya.shirsat3521/viz/Dunnhumby_Sales_Analytics/ExecutiveOverview)

A full-pipeline analytics case study built on real US grocery retail transaction data (Dunnhumby's "Complete Journey" dataset) — covering data cleaning, SQL data modeling, RFM customer segmentation, and an interactive Tableau dashboard.

---

## 1. Business Problem

A grocery retailer wants to understand two things: **where its sales are actually coming from** (which departments, and how sales trend month to month), and **which customers are the most valuable and at risk of churning**, so marketing spend can be targeted rather than blanket-applied across all 2,500 households.

## 2. Business Questions

- What are our total sales, and how have they trended over the year?
- Which departments drive the majority of revenue?
- Which customers are our most valuable ("Champions"), and which are slipping away ("At Risk")?
- How many customers fall into each behavioral segment, and what should we do differently for each group?

## 3. Data

Source: [Dunnhumby "The Complete Journey"](https://www.dunnhumby.com/source-files/) — real, anonymized transaction data from an actual US grocery retailer, covering ~2,500 households over roughly 2 years (711 days). Eight relational tables: transactions, household demographics, product catalog, and campaign/coupon data.

**Known limitation:** only 801 of 2,500 households (32%) have demographic data attached. Rather than dropping the other 68%, every household is flagged with a `has_demographics` indicator so the gap is explicit and transparent rather than silently hidden.

## 4. Data Preparation

Done in Python (pandas): converted the dataset's relative day numbers into real calendar dates, calculated net sales value (list price minus retail and coupon discounts), and validated referential integrity (no orphan product IDs, no negative quantities) before any modeling began. See `/notebooks/01_cleaning.ipynb`.

## 5. Data Model

Built as a star schema in SQLite — one fact table, three dimension tables:

- **fact_transactions** — household_key, product_id, store_id, basket_id, date_key, quantity, net_sales_value (2,595,732 rows)
- **dim_household** — household_key + demographics + has_demographics flag (2,500 rows)
- **dim_product** — product_id, department, commodity, brand, manufacturer (92,353 rows)
- **dim_date** — date_key, day_of_week, year_month, is_weekend (711 rows)

Full SQL in `/sql/build_schema.sql`.

## 6. Analysis

**RFM Segmentation:** built using Tableau LOD (Level of Detail) expressions to calculate Recency, Frequency, and Monetary value per household, independent of row-level context. Each household is scored 1-5 on each dimension using percentile-based thresholds, then classified into five segments.

## 7. Dashboard

Built in Tableau Public, with an interactive filter action: clicking any department bar filters the total sales KPI and trend line to just that department.

[**→ View the live interactive dashboard**](https://public.tableau.com/app/profile/riya.shirsat3521/viz/Dunnhumby_Sales_Analytics/ExecutiveOverview)
[ **Customer Segmentation dashboard**](https://public.tableau.com/app/profile/riya.shirsat3521/viz/Dunnhumby_Sales_Analytics/CustomerSegmentation)

## 8. Insights

- **Total net sales across the dataset: $6,616,500.**
- **Grocery is the dominant department**, driving $3,253,479 — roughly 49% of total sales — more than the next 8 departments combined (Drug GM: $943,626, Kiosk-Gas: $526,997, Produce: $488,662).
- Monthly sales trended upward from a **January low of $363,976 to an October peak of $653,255**, before dropping sharply to **$422,424 in December** — a pattern worth further investigation (potential seasonality or data-period cutoff effect).
- Customer segmentation is well-balanced across the base of 2,500 households:

| Segment | Households | % of Base |
|---|---|---|
| Lost | 643 | 25.7% |
| Loyal Customers | 632 | 25.3% |
| Champions | 543 | 21.7% |
| Developing | 527 | 21.1% |
| At Risk | 155 | 6.2% |

- The **"At Risk" segment (155 households)** is small but high-value — these are households with historically high frequency and spend whose most recent purchase has drifted further out than the "Champions" threshold. They represent an outsized retention opportunity relative to their size.


Revenue concentration by segment reveals an imbalance headcount alone doesn't show:

| Segment | Households | % of Base | Revenue | % of Revenue | Avg. Revenue/Household |
|---|---|---|---|---|---|
| Champions | 543 | 21.7% | $3,218,186 | 48.6% | $5,926 |
| Loyal Customers | 632 | 25.3% | $1,701,091 | 25.7% | $2,692 |
| Developing | 527 | 21.1% | $701,553 | 10.6% | $1,331 |
| At Risk | 155 | 6.2% | $538,206 | 8.1% | $3,472 |
| Lost | 643 | 25.7% | $457,464 | 6.9% | $711 |

Champions are just 21.7% of households but drive 48.6% of total revenue — nearly half the business rests on roughly 1 in 5 customers.
At Risk households average $3,472 in historical spend — higher than Loyal Customers ($2,692) — confirming this segment isn't just "smaller," it's genuinely high-value and worth prioritizing for retention over the much larger but low-value Lost segment.
Lost is the single largest segment by headcount (643, 25.7% of the base) but contributes only 6.9% of revenue — reinforcing that broad reactivation campaigns aimed at this group would have limited ROI compared to focused retention on At Risk.
The Frequency-vs-Monetary scatter shows Champions (green) clustering in the upper-right as expected, with several standout outliers spending $25K–$36K individually — worth flagging as either genuine VIP households or a data quality check (e.g., a business account misclassified as a single household).

## 9. Recommendations

1. **Prioritize retention outreach toward the 155 "At Risk" households first** — they have proven high historical value, making them a higher-ROI retention target than the larger but lower-value "Lost" segment.
2. **Investigate the December sales drop** before assuming it's seasonal — confirm whether it reflects genuine demand softness or simply a partial/incomplete final month in the dataset.
3. **Since Grocery alone drives ~49% of revenue**, evaluate whether current promotional/campaign spend allocation across departments reflects this concentration, or is spread too evenly relative to where revenue actually originates.

## 10. Business Impact

If even 20% of the 155 "At Risk" households (≈31 households) can be retained through targeted outreach rather than lapsing into "Lost," and assuming their spend pattern is preserved at the segment's observed average, this represents a direct, defensible revenue-retention opportunity — a far more targeted intervention than a blanket retention campaign across all 2,500 households.

---

## Snowflake (cloud warehouse)

Loaded the star schema (fact_transactions + three dimension tables) into Snowflake and rebuilt two analyses in SQL:

- **Net sales by department and household income** — a three-table join (`snowflake/02_sales_by_department_income.sql`)
- **Household spend ranking** — `RANK()` and a window-function share of total sales (`snowflake/03_household_spend_rank.sql`)

Load steps and a table fix are recorded in `snowflake/01_load_and_fix_tables.sql`. Some department/income groups show negative net sales because of returns and discount adjustments in the source data.

## Tech Stack

Python (pandas) → SQLite and Snowflake (SQL data modeling) → Tableau Public (dashboard + RFM analysis)

## Repository Structure

```
dunnhumby-customer-analytics/
├── README.md
├── notebooks/
│   └── 01_cleaning.ipynb
├── sql/
│   └── build_schema.sql
├── snowflake/
│   ├── 01_load_and_fix_tables.sql
│   ├── 02_sales_by_department_income.sql
│   └── 03_household_spend_rank.sql
└── dashboard/
    └── screenshots/
```

## Data Source Note

Raw CSVs are not included in this repository (large files, and publicly redistributable from the source). Download directly from [Dunnhumby's source files page](https://www.dunnhumby.com/source-files/) or via the `completejourney-py` Python package.
