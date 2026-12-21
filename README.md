# Olist: sellers, sales and delivery

What helps or hurts sales on Olist?

*Work in progress: delivery, reviews, seller acquisition (channels, time to close, activation) and sales analysis are complete. The Power BI dashboard is next.*

## Key findings
1. Late orders average a 2.27 review score vs 4.29 for on-time ones.
2. Late seller handover raises the late share from 5.3% to 20.5%,
   but 72% of late orders were handed over on time.
3. The late share grows with distance: from 4.5% to 9.4%.
4. Lead-to-deal conversion depends on the channel (p < 0.001, weak association):
   paid search 12.3% and organic search 11.8% vs social 5.6% and email 3.0% (overall 10.5%).
5. Monthly GMV grew from R$120k (Jan 2017) to R$1.00M (Nov 2017), then stayed
   at R$850k-990k through Aug 2018. Growth came from order volume (787 to 7,421
   orders a month); the average order value stayed at R$125-153.
6. Demand is concentrated: SP, RJ and MG buyers bring 63.4% of GMV. Sellers are
   even more concentrated: SP sellers bring 64.4% of GMV against 38.3% for SP buyers.
7. No single category exceeds 10% of GMV (health_beauty 9.3%, watches_gifts 8.9%,
   bed_bath_table 7.7%); the top 10 categories bring 62.4%.
8. Sales are highly concentrated: the top 10% of sellers (303 of 3,029) generate 67.4% of GMV
   and the top 20% generate 82.5%, while the bottom half brings only about 3.3%.
9. Time to close a deal depends on the channel: among channels with 50+ deals the median is 10–15 days,
   but 30 days for social. Segment medians range from 8 to 22 days (segments with 20+ deals).
10. The share of sellers who start selling within 90 days of the deal differs between acquisition channels.
    Of the 667 deals with a full 90-day window, 43.3% were activated (at least one order).
    `paid_search` has the highest activation rate, 54.8% against 40.1% in all other channels
    (Fisher's exact test, p = 0.0018, significant after a Bonferroni correction).
    GMV in the first 90 days does not differ significantly between channels (Kruskal-Wallis, p = 0.075),
    including among activated sellers only (p = 0.45). See `notebooks/03_seller_activation.ipynb`.
    
## Dashboard

Two-page Power BI dashboard built on the same data. File: [`powerbi/olist_dashboard.pbix`](powerbi/olist_dashboard.pbix)

### Page 1. Olist Sales Overview (questions 3, 4, 5)

KPI cards (total GMV, active sellers, top 10% sellers' share of GMV, top 3 buyer states' share, top 10 categories' share), monthly GMV and orders, a Pareto chart of GMV by seller decile, top 10 categories, and top 10 buyer and seller states. A slicer by buyer state recalculates the state-based visuals and cards.

![Olist Sales Overview](images/olist_sales_overview.png)

### Page 2. Olist Seller Acquisition, Time to Close (question 2)

Median days from first contact to a won deal: 14 (841 closed deals; 1 deal with a negative duration is excluded). The page shows medians by acquisition channel and by business segment. Medians are exact, and small groups are hidden (channels under 15 deals, segments under 20).

![Olist Seller Acquisition](images/olist_seller_acquisition.png)

The control numbers on the dashboard match the SQL results in `sql/`.

## Recommendations
1. Recalculate delivery estimates for long routes and high-risk states.
2. Send sellers automatic reminders before the handover deadline.
3. Test a 2-day buffer (about 21% fewer late orders) and track sales.
4. Flag orders at risk and inform buyers early.
5. Fix lead source tracking ("unknown" is 1,159 of 8,000 leads),
   prioritise search channels and review email and social campaigns.
6. Recruit sellers in high-demand states with few sellers (RJ, RS) to shorten
   delivery routes, and test the effect on late deliveries.
7. Set up retention for the top 10% of sellers (regular monitoring of their sales and activity)
   and a growth programme for mid-tier sellers to reduce dependence on the leaders.
8. Plan a longer follow-up for social leads and do not treat a lead as lost after the first few weeks.
9. Treat `paid_search` as the most promising channel for recruiting active sellers,
    but confirm it on more data: with a stricter definition (2 or more orders in 90 days)
   the difference is no longer significant after correction.
   Almost half of the signed sellers (322 of 667) have no orders at all in the data,
   so consider onboarding support in the first weeks after the deal, whatever the channel.

## Notebooks and SQL

- [`01_delivery_reviews.ipynb`](notebooks/01_delivery_reviews.ipynb): delivery times, late orders and review scores (questions 6 and 7).
- [`02_seller_channels.ipynb`](notebooks/02_seller_channels.ipynb): lead-to-deal conversion by channel (question 1).
- [`03_seller_activation.ipynb`](notebooks/03_seller_activation.ipynb): seller activation and GMV in the first 90 days by channel (question 8).

The charts are shown in the notebooks. SQL queries are in the [`sql/`](sql/) folder.

## Data and tools
- [Brazilian E-Commerce by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce): orders, sellers, delivery and reviews
- [Marketing Funnel by Olist](https://www.kaggle.com/datasets/olistbr/marketing-funnel-olist): seller leads and closed deals

SQL Server, BigQuery, Python (pandas, scipy, matplotlib).
Planned: Power BI.

## Limitations
- Data covers 2016-2018.
- Findings show associations, not proven causes.
- No commission or subscription data.
- No marketing cost data, so channel profitability is unknown.
- GMV excludes freight and canceled or unavailable orders.
- Sales analysis covers Jan 2017 - Aug 2018; 2016 and Sep 2018 are nearly empty.
- Order counts by seller state and by category overlap, so they do not add up to the total.
- Seller concentration shows where GMV comes from, not how much would be lost if top sellers left: some buyers might switch to other sellers.
- Time to close is based on closed deals only, and the differences between channels and segments were not tested for statistical significance.
  Medians are exact (for an even number of deals, the mean of the two middle values), so they can end in .5.
- Question 8 uses only deals with a full 90-day window (667 of 842).
  Activation means at least one order and says nothing about seller quality.
  The channel is missing for 165 of the 667 deals (`unknown`), small channels were merged,
  and `paid_search` was singled out after looking at the data (a Bonferroni correction was applied).
  The result is an association, not a cause.
