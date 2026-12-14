# Olist: sellers, sales and delivery

What helps or hurts sales on Olist?

*Work in progress: the delivery and reviews part is complete.*

## Key findings
1. Late orders average a 2.27 review score vs 4.29 for on-time ones.
2. Late seller handover raises the late share from 5.3% to 20.5%,
   but 72% of late orders were handed over on time.
3. The late share grows with distance: from 4.5% to 9.4%.

## Dashboard
Coming soon.

## Recommendations
1. Recalculate delivery estimates for long routes and high-risk states.
2. Send sellers automatic reminders before the handover deadline.
3. Test a 2-day buffer (about 21% fewer late orders) and track sales.
4. Flag orders at risk and inform buyers early.

## Data and tools
[Brazilian E-Commerce by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

SQL Server, Python (pandas, scipy, matplotlib).
Planned: BigQuery, Power BI.

## Limitations
- Data covers 2016-2018.
- Findings show associations, not proven causes.
- No commission or subscription data.
- No marketing cost data, so channel profitability is unknown.
