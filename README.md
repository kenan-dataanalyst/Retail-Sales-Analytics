# Retail Sales Analytics: SQL, Excel & Power BI

End-to-end analysis of ~300K retail transactions ($412M total revenue): data cleaning and quality auditing in Excel, business-focused SQL queries (Oracle), and an interactive Power BI dashboard that answers where revenue comes from, who the valuable customers are, and how sales evolve over time.

![Dashboard preview](dashboard.jpg)

---

## Table of Contents
- [Business Problem](#business-problem)
- [Dataset](#dataset)
- [Tools & Skills](#tools--skills)
- [Project Workflow](#project-workflow)
- [Repository Structure](#repository-structure)
- [Key Findings](#key-findings)
- [Recommendations](#recommendations)
- [SQL Analysis Overview](#sql-analysis-overview)
- [Power BI Dashboard](#power-bi-dashboard)
- [How to Reproduce](#how-to-reproduce)
- [Limitations & Next Steps](#limitations--next-steps)
- [Author](#author)

---

## Business Problem

A retail company wants to understand its sales performance in order to make better decisions on inventory, marketing and customer retention. This project answers:

1. Which product categories drive the most revenue?
2. Which customer segments (Regular / New / Premium) contribute most, and how much does each customer spend?
3. Who are the top customers by lifetime value?
4. How do orders and revenue change over time (year / month)?
5. Which payment and shipping methods are preferred?
6. How important are repeat customers compared to one-time buyers?

## Dataset

| Item | Details |
|---|---|
| Source | Public retail transactions dataset (Kaggle) |
| Size | ~300K retail transactions |
| Period | 2023 – 2024 |
| Grain | One row per transaction |

**Main columns:** `Transaction_ID`, `Customer_ID`, `Name`, `Customer_Segment`, `Product_Category`, `Total_Amount`, `Year`, `Month`, `Payment_Method`, `Shipping_Method`.

> The data is synthetic/public and used for educational purposes only.

## Tools & Skills

| Area | Tools |
|---|---|
| Data cleaning & exploration | Microsoft Excel (Summary & Data Quality profiling, NULL & anomaly checks) |
| Querying & analysis | SQL (Oracle): CTEs, window functions (`RATIO_TO_REPORT`), subqueries, aggregations, `CASE`, views |
| Visualization | Power BI (`.pbix` & `.pbip` project files, DAX measures, slicers, KPI cards, bar / donut / line charts) |

## Project Workflow

~~~
Raw data  →  Excel data quality check  →  SQL analysis (9 queries)  →  SQL view  →  Power BI dashboard  →  Insights & recommendations
~~~

1. **Data Quality Check (Excel):** Audited record completeness, missing values (`NULL`s), and summary distributions in `new_retail_data_summary_dataquality - .xlsx`.
2. **Analysis (SQL):** Nine business questions answered with queries filtered for `NULL`s and invalid records in `new_retail_data.sql`.
3. **Modeling:** Created the view `vw_retail_powerbi` as a clean source for the dashboard.
4. **Visualization (Power BI):** KPI cards plus breakdowns by category, segment, payment and shipping method, and time, with payment method and year slicers.

## Repository Structure

~~~
├── readme.md
├── dashboard.jpg
├── excel/
│   └── new_retail_data_summary_dataquality - .xlsx
├── powerbi/
│   ├── new retail_data_dashboard.pbix
│   ├── new retail_data_dashboard.pbip
│   ├── new retail_data_dashboard.Report/
│   └── new retail_data_dashboard.SemanticModel/
└── sql/
    └── new_retail_data.sql
~~~

## Key Findings

- **Category mix:** Electronics is the largest category (23.63% of revenue), followed by Grocery, Clothing, Books and Home Decor sharing the rest fairly evenly, with a consistent average order value (~1,368) across categories.
- **Segments:** Regular customers form the core of the business (~199.5M revenue), followed by New customers ahead of Premium, with similar average order values (~1,350–1,382) across segments and categories.
- **Repeat customers:** Repeat customers (76,909 buyers, ~87.6%) drive almost all revenue (~397M, ~96.4%), while single-order buyers (10,844) contribute only ~3.6% (~14.8M).
- **Seasonality & trend:** Sales are steady across 2023 and strong in early 2024 (Jan–Feb), then drop sharply from June 2024 onward (with occasional high-value transactions such as September's 1,638+ average order value).
- **Payments & shipping:** Credit Card leads in orders and revenue across shipping methods (Express, Same-Day, Standard), followed by Debit Card and Cash, while PayPal is lower but steady.
- **Data quality:** A small number of records have missing values (`customer_id`, `transaction_id`, `product_category`, `customer_segment`, `shipping_method`, `total_amount`, `year`, `month`), making `NOT NULL` filters and `COUNT(DISTINCT transaction_id)` essential.

## Recommendations

1. **Protect repeat revenue:** Invest in loyalty and retention programs; this is where ~96.4% of revenue comes from.
2. **Convert New → Regular:** Launch onboarding and second-purchase incentives for first-time buyers.
3. **Electronics focus:** Secure stock and marketing support for Electronics; use cross-sell/bundles in other categories to lift average order value.
4. **Investigate the mid-2024 drop:** Check whether the sharp decline from June 2024 onward reflects customer/order drop-off or data pipeline gaps, and build a recovery plan.
5. **Re-engage inactive customers** with targeted campaigns rather than mass advertising.

## SQL Analysis Overview

| # | Business question | Techniques |
|---|---|---|
| 1 | Revenue contribution and share by category | `GROUP BY`, `RATIO_TO_REPORT() OVER ()` |
| 2 | Spend, customer count and spend per customer by segment | Aggregations, `COUNT(DISTINCT)` |
| 3 | Top customers by lifetime value | Aggregations, ranking by `ORDER BY` |
| 4 | Monthly orders and revenue trend | Time-based grouping (`YEAR`, `MONTH`) |
| 5 | Payment and shipping method performance | Multi-column grouping |
| 6 | Transactions above the overall average | Scalar subquery |
| 7 | Segment × category revenue distribution | Cross-dimensional aggregation |
| 8 | Repeat vs single-order customers | CTE, `CASE WHEN` |
| 9 | Categories with above-average order value | `HAVING` with scalar subquery |
| + | BI-ready dataset | `CREATE OR REPLACE VIEW` (`vw_retail_powerbi`) |

Example (query 8, repeat vs single-order customers):

~~~sql
WITH customer_stats AS (
     SELECT customer_id,
            count(DISTINCT transaction_id) AS order_count,
            sum(total_amount) AS total_spent
       FROM new_retail_data 
      WHERE customer_id IS NOT NULL
        AND transaction_id IS NOT NULL 
     GROUP BY customer_id
)
SELECT CASE WHEN order_count=1 THEN 'Single Order'
            ELSE 'Repeat Customer'
       END AS customer_type,
       count(customer_id) AS customer_count,
       round(sum(total_spent),2) AS total_revenue
  FROM customer_stats
 GROUP BY CASE WHEN order_count=1 THEN 'Single Order'
               ELSE 'Repeat Customer'
          END 
 ORDER BY total_revenue DESC;
~~~

## Power BI Dashboard

**Page 1: Retail Sales & Customer Dashboard**
- **KPI cards:** Total Revenue (`412M`), Total Orders (`294K`), Customers (`87K`), Avg Order Value (`1,37K`)
- **Charts:**
  - Revenue by Product Category (column chart)
  - Revenue by Customer Segment (donut chart)
  - Monthly Sales Trend (line chart)
  - Revenue by Payment & Shipping Method (stacked bar chart)
  - Yearly Sales Trend (column chart)
- **Slicers:** Payment Method, Year

## How to Reproduce

1. Review `excel/new_retail_data_summary_dataquality - .xlsx` for data quality and summary checks.
2. Load the dataset into an Oracle table named `new_retail_data` and run `sql/new_retail_data.sql` query by query (the view statement creates `vw_retail_powerbi`).
3. Open `powerbi/new retail_data_dashboard.pbix` (or `new retail_data_dashboard.pbip`) in Power BI Desktop and refresh the data source if needed.

## Limitations & Next Steps

- Results depend on the dataset's synthetic nature and on the `NOT NULL` filters used in each query.
- The sharp decline from June 2024 onward should be verified against source data and business operations.
- Next steps: RFM segmentation, cohort/retention analysis, customer churn indicators, forecasting.

## Author

**Kənan Qurayışov** — Data Analyst  
[GitHub](https://github.com/kenan-dataanalyst) · [LinkedIn](https://www.linkedin.com/in/k%C9%99nan-quray%C4%B1%C5%9Fov)