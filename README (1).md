# Olist E-Commerce Analysis: Late Delivery, Bad Reviews and Customer Retention

An end-to-end data analytics project on real, anonymised orders from Olist, a Brazilian online marketplace.
The analysis was done in **both SQL (PostgreSQL) and Python (pandas)** and presented in a **Power BI** dashboard.

## Business questions
1. How did sales change, and was it driven by the number of orders or their size?
2. Is late delivery linked to bad reviews?
3. Which states have the most late deliveries?
4. Which customer groups bring the most revenue?
5. Do customers come back?

## Data
- Source: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle), licence CC BY-NC-SA 4.0
- Scope: 96,203 delivered orders, January 2017 to August 2018

## Tools and skills
| Tool | Used for |
|---|---|
| PostgreSQL | Table creation, CSV loading, joins, CTEs, views, window functions, RFM and cohort queries |
| Python (pandas, matplotlib) | Quality checks, cleaning, analysis, RFM segmentation, cohort retention |
| scikit-learn | Predicting bad reviews (logistic regression and random forest) |
| Power BI | Data model, DAX measures, four-page dashboard |

## Process
1. Checked the raw tables for missing values and duplicates.
2. Kept the latest review per order and summarised items to one row per order, to avoid double counting.
3. Analysed sales, delivery, reviews and customers in SQL and in Python.
4. Built a simple model to flag likely bad reviews.
5. Exported the results to Power BI.

## Key findings
- **Revenue:** R$ 13.18 million. January to August 2018 was about 141% higher than the same months of 2017.
- **Top categories:** health and beauty, watches and gifts, bed bath and table.
- **Late delivery:** 6.8% of orders arrived late. About 62% of reviewed late orders got 1-2 stars, against 9% of on-time orders.
- **Severity:** the bad review rate was 32% at 1-3 days late, 68% at 4-7 days and 79% at 8 or more days.
- **Other causes:** about two thirds of bad reviews came from orders that were not late.
- **States:** among states with 500+ reviewed orders, MA, CE, RJ and BA had the highest late rates.
- **Retention:** only about 3% of customers (2,789 of 93,096) ordered more than once.
- **Segments:** "Lapsed big spenders" brought about 31% of revenue.
- **Model:** a modest AUC of about 0.65 on later, unseen orders, so it can help prioritise follow-ups but is not highly accurate.

## Recommendations
1. Warn customers early when an order is likely to miss its promised date.
2. Review carriers and delivery estimates in states with high late rates.
3. Investigate why orders with several items get more bad reviews.
4. Test a win-back offer for lapsed big spenders, using a control group.

## Dashboard
1. Executive Overview
2. Delivery and Reviews
3. Customer Segments
4. Cohort Retention

![Executive Overview](screenshots/1_overview.png)
![Delivery and Reviews](screenshots/2_delivery.png)
![Customer Segments](screenshots/3_segments.png)
![Cohort Retention](screenshots/4_retention.png)

## Repository structure
```
├── README.md
├── python/olist_project.ipynb
├── sql/01_setup_and_load.sql
├── sql/02_analysis.sql
├── dashboard/Olist_Dashboard.pbix
└── screenshots/
```

## Limitations
- Results cover delivered orders only.
- The link between late delivery and bad reviews is an association, not proof of cause.
- The data ends in 2018, so it does not describe current performance.
