# Olist: from seller acquisition to customer review

Olist connects small Brazilian sellers with online marketplaces. This project follows the seller's path through four stages (acquisition, sales, delivery, reviews) and asks one question: **where does the business have room to grow, and where are the risks?**

Eight business questions are answered with SQL Server, BigQuery, Python and a two-page Power BI dashboard. The numbers below can be reproduced from the notebooks and SQL files in this repository.

## The 8 questions at a glance

| # | Question | Short answer | Section |
|---|----------|--------------|---------|
| 1 | Does lead-to-deal conversion differ between channels? | Yes, but the association is weak. Search channels convert best (12%), social and email worst (6% and 3%). | [1](#1-where-sellers-come-from) |
| 2 | How long does it take to close a deal? | Median 14 days; 30 days for social leads. | [1](#1-where-sellers-come-from), [dashboard, page 2](#page-2-olist-seller-acquisition-time-to-close-question-2) |
| 3 | How did GMV and orders change by month? | Orders grew from 787 to 7,421 a month during 2017, then stayed on a plateau in 2018. | [2](#2-what-sells-and-who-sells-it), [dashboard, page 1](#page-1-olist-sales-overview-questions-3-4-5) |
| 4 | Which categories and states bring the most GMV? | Three buyer states bring 63% of GMV; the top seller state brings 64%; the top 10 categories bring 62%. | [2](#2-what-sells-and-who-sells-it), [dashboard, page 1](#page-1-olist-sales-overview-questions-3-4-5) |
| 5 | How much do sales depend on the largest sellers? | Top 10% of sellers bring 67% of GMV. | [2](#2-what-sells-and-who-sells-it), [dashboard, page 1](#page-1-olist-sales-overview-questions-3-4-5) |
| 6 | What is associated with late delivery? | Seller handover delay, distance and destination state. Weight barely matters. | [3](#3-delivery) |
| 7 | Do review scores differ for late orders? | Yes: 2.27 vs 4.29, a large and significant difference. | [4](#4-reviews) |
| 8 | Which channels bring sellers who start selling? | `paid_search`: 55% activated within 90 days against 40% elsewhere. GMV does not differ. | [1](#1-where-sellers-come-from) |

## Key recommendations

| # | Recommendation | Evidence | Questions |
|---|----------------|----------|-----------|
| 1 | Set up retention for the top 10% of sellers and a growth programme for mid-tier sellers. | The top 10% of sellers bring 67.4% of GMV. | 5 |
| 2 | Recalculate delivery estimates for long routes and high-risk states; test a 2-day buffer. | A 2-day buffer would cut late orders by about 21% (in a simulation). | 6 |
| 3 | Send sellers automatic reminders before the handover deadline; flag orders at risk and inform buyers early. | Late handover raises the late share from 5.3% to 20.5%; one week of delay cuts the review score from 4.29 to about 2. | 6, 7 |
| 4 | Recruit sellers closer to high-demand states and test the effect on late deliveries. | Seller GMV is concentrated in one state (SP, 64.4%), and the late share grows with distance (4.5% to 9.4%). | 4, 6 |
| 5 | Fix lead source tracking, prioritise search channels, review email and social campaigns. | 1,159 of 8,000 leads have an unknown channel; email converts at 3.0%. | 1 |
| 6 | Plan a longer follow-up for social leads. | Social deals take a median of 30 days against 10-21 days for the other large channels. | 2 |
| 7 | Treat `paid_search` as the most promising channel for active sellers (confirm on more data) and add onboarding support in the first weeks. | 54.8% activated against 40.1%; 322 of 667 signed sellers have no orders at all. | 8 |

## 1. Where sellers come from

Olist's marketing funnel has 8,000 leads and 842 closed deals, an overall conversion of 10.5%.

**Question 1. Does conversion depend on the channel?** Yes, but weakly (chi-square test, p < 0.001, Cramér's V = 0.13). Paid search (12.3%) and organic search (11.8%) convert best; social (5.6%) and email (3.0%) convert worst. Leads with an unknown channel convert best of all (16.7%), which points to a tracking problem rather than a real channel. Source: [`sql/05_funnel_bigquery.sql`](sql/05_funnel_bigquery.sql), [`notebooks/02_seller_channels.ipynb`](notebooks/02_seller_channels.ipynb).

![Lead-to-deal conversion by channel](images/conversion_by_channel.png)

**Question 2. How long does it take to close a deal?** The median is 14 days (841 closed deals; one deal with a negative duration was excluded). The median is used because a few very long deals (up to 427 days) would distort the mean. Social deals are the slowest. Medians by business segment (the seller's line of business, the `business_segment` field, e.g. sports_leisure or home_decor) range from 8 to 22 days, and 10 of the 14 segments with 20+ deals close within 15 days (see [`sql/09_time_to_close.sql`](sql/09_time_to_close.sql), part C) and on [dashboard page 2](#page-2-olist-seller-acquisition-time-to-close-question-2). Differences between channels and business segments were not tested for significance.

| Channel | Deals | Median days | Mean days |
|---------|------:|------------:|----------:|
| direct_traffic | 56 | 10 | 31.1 |
| unknown | 193 | 11 | 41.9 |
| organic_search | 270 | 14.5 | 50.2 |
| paid_search | 195 | 15 | 56.6 |
| referral | 24 | 18.5 | 32.5 |
| email | 15 | 21 | 52.2 |
| social | 75 | 30 | 61.0 |

Channels with fewer than 15 deals (`display`, `other`, `other_publicities`) are not shown. Source: [`sql/09_time_to_close.sql`](sql/09_time_to_close.sql).

**Question 8. Which channels bring sellers who start selling?** A seller is "activated" if they have at least one order within 90 days after the deal. Of the 667 deals with a full 90-day window, 43.3% were activated. `paid_search` stands out: 54.8% against 40.1% in all other channels (Fisher's exact test, p = 0.0018, significant after a Bonferroni correction). With a stricter definition (2 or more orders) the difference is no longer significant after correction. GMV in the first 90 days does not differ significantly between channels (Kruskal-Wallis, p = 0.075), even among activated sellers only (p = 0.45). Channels differ in how many sellers start selling, not in how much a seller who has started brings. Almost half of the signed sellers (322 of 667) have no orders in the data at all. Source: [`notebooks/03_seller_activation.ipynb`](notebooks/03_seller_activation.ipynb), [`sql/10_seller_activation_data.sql`](sql/10_seller_activation_data.sql).

![Seller activation within 90 days by channel](images/activation_by_channel.png)

> **Next:** a signed seller is only the start. What do sellers sell, and how much do sales depend on a few of them?

## 2. What sells and who sells it

**Question 3. How did GMV and orders change by month?** Orders grew from 787 (January 2017) to 7,421 (November 2017, the peak, GMV R$1.00M). In 2018 sales stayed on a plateau of 6.1-7.2 thousand orders a month, and June-August 2018 were lower than March-May. The average order value was stable at R$125-153. August 2018 against August 2017: orders +50%, GMV +49%. Period: 2017-01 to 2018-08, because 2016 (3 months with 2, 290 and 1 orders) and September 2018 (1 order) are almost empty. GMV is the sum of item prices without freight, excluding canceled and unavailable orders. Source: [`sql/06_gmv_by_month.sql`](sql/06_gmv_by_month.sql); the monthly chart is on [dashboard page 1](#page-1-olist-sales-overview-questions-3-4-5).

**Question 4. Which categories and states bring the most GMV?** The top 10 categories bring 62.4% of GMV and no single category exceeds 10%. Demand is concentrated: buyers from SP (38.3%), RJ (13.4%) and MG (11.7%) bring 63.4% of GMV, although buyers are spread over 27 states. Sellers are even more concentrated: SP (64.4%), PR (9.3%), MG (7.4%), RJ (6.2%) and SC (4.6%) bring 91.9%, and sellers exist in only 22 states. About 71% of orders contain an item from an SP seller.

| Rank | Category | Orders | GMV, R$ | Share of GMV |
|-----:|----------|-------:|--------:|-------------:|
| 1 | health_beauty | 8,757 | 1,251,145.54 | 9.30% |
| 2 | watches_gifts | 5,599 | 1,194,824.97 | 8.88% |
| 3 | bed_bath_table | 9,394 | 1,035,485.07 | 7.70% |
| 4 | sports_leisure | 7,656 | 977,728.77 | 7.27% |
| 5 | computers_accessories | 6,636 | 902,922.70 | 6.71% |
| 6 | furniture_decor | 6,373 | 721,584.27 | 5.37% |
| 7 | housewares | 5,838 | 625,538.73 | 4.65% |
| 8 | cool_stuff | 3,609 | 619,724.39 | 4.61% |
| 9 | auto | 3,863 | 585,177.48 | 4.35% |
| 10 | garden_tools | 3,500 | 479,650.06 | 3.57% |
| | **Top 10 total** | | **8,393,781.98** | **62.41%** |

The share is calculated from the GMV of all categories (R$13,449,529.68). Orders are counted per category, so an order with items from several categories appears in each; do not sum the column.

`bed_bath_table` is first by number of orders (9,394) but third by GMV; `watches_gifts` is second by GMV with only 5,599 orders (average order about R$213). The category, buyer-state and seller-state charts are on [dashboard page 1](#page-1-olist-sales-overview-questions-3-4-5). Source: [`sql/07_gmv_by_category_and_region.sql`](sql/07_gmv_by_category_and_region.sql).

**Question 5. How much do sales depend on the largest sellers?** Strongly. The 3,029 active sellers were split into ten equal groups by GMV. The top group (about 303 sellers) brings 67.4% of GMV, the top two groups 82.5%, and the bottom five groups only about 3.3%. This shows concentration, not how much would be lost if top sellers left: some buyers might switch to other sellers.

| Seller decile (1 = top 10%) | Sellers | Share of GMV | Cumulative share |
|---:|---:|---:|---:|
| 1 | 303 | 67.4% | 67.4% |
| 2 | 303 | 15.1% | 82.5% |
| 3 | 303 | 7.7% | 90.2% |
| 4 | 303 | 4.1% | 94.3% |
| 5 | 303 | 2.4% | 96.7% |
| 6 | 303 | 1.5% | 98.2% |
| 7 | 303 | 0.9% | 99.1% |
| 8 | 303 | 0.5% | 99.6% |
| 9 | 303 | 0.3% | 99.9% |
| 10 | 302 | 0.1% | 100.0% |

Source: [`sql/08_seller_concentration.sql`](sql/08_seller_concentration.sql).

The charts for questions 3-5 are on page 1 of the [dashboard](#dashboard).

> **Next:** sales are concentrated twice: in a few buyer states and in one seller state. Parcels often travel far. Does that show up in delivery?

## 3. Delivery

**Question 6. What is associated with late delivery?** An order is late if it arrived after the estimated date. Of 95,824 delivered orders with a review, 6.7% (6,381) were late.

- **Seller handover:** when the seller handed the parcel to the carrier late, the late share is 20.5% against 5.3%. But 72% of late orders were handed over on time, so seller discipline alone would not solve the problem.
- **Distance:** the late share grows steadily from 4.5% for the closest fifth of orders to 9.4% for the farthest fifth. Interstate orders are late more often (7.9% against 4.5%).
- **Destination state:** AL (21%), MA (17%) and SE (15%) are far above the 6.7% average. In absolute numbers SP and RJ matter most because of their volume.
- **Weight:** little effect (6.0% to 7.4% across weight groups, no steady rise).

![Share of late orders by customer state](images/late_share_by_state.png)

These are associations, not proven causes. A simulation shows that adding a 2-day buffer to the estimated date would cut late orders by about 21% (from 6.7% to 5.2%), assuming actual delivery times stay the same. Source: [`notebooks/01_delivery_reviews.ipynb`](notebooks/01_delivery_reviews.ipynb).

> **Next:** late deliveries are not common, but does the buyer notice them?

## 4. Reviews

**Question 7. Do review scores differ for late orders?** Yes. Late orders average 2.27 against 4.29 for on-time ones. The difference is significant and large (Mann-Whitney U test, p < 0.001, rank-biserial correlation 0.64). The score drops sharply during the first week of delay (4.29 on time, 3.29 at 1-3 days, 2.10 at 4-7 days) and then levels off at about 1.7. Source: [`notebooks/01_delivery_reviews.ipynb`](notebooks/01_delivery_reviews.ipynb).

![Average review score by days late](images/review_score_by_delay.png)

This closes the loop: a seller is acquired through a channel, concentrates sales in one state, ships over long distances, and a late parcel costs the review score. The recommendations at the top of this page address each stage.

## Dashboard

A two-page Power BI dashboard built on the same data (SQL Server and BigQuery tables loaded into one model, measures written in DAX). The control numbers on the dashboard match the SQL results in `sql/`. GMV is the sum of item prices, excluding canceled and unavailable orders and freight.

The dashboard file (.pbix) is available on [Google Drive](https://drive.google.com/file/d/1-Hy53gJfkh852Ya2uOJU1rZZDX11UGJy/view?usp=drive_link)

### Page 1. Olist Sales Overview (questions 3, 4, 5)

KPI cards (total GMV, 3,029 active sellers, top 10% sellers' share 67.4%, top 3 buyer states' share 63.4%, top 10 categories' share 62.4%), monthly GMV and orders, a Pareto chart of GMV by seller decile, and the top 10 categories, buyer states and seller states.The Buyer State slicer filters total GMV, active sellers, the top 10 categories card and chart, and the monthly chart. The other visuals always show all states.

![Olist Sales Overview](images/olist_sales_overview.png)

### Page 2. Olist Seller Acquisition, Time to Close (question 2)

Median days from first contact to a won deal: 14 (841 closed deals; one deal with a negative duration is excluded). The page shows medians by acquisition channel (channels with 15+ deals) and by business segment (segments with 20+ deals). Medians are exact.

![Olist Seller Acquisition](images/olist_seller_acquisition.png)

## Data and tools

**Data**
- [Brazilian E-Commerce by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce): 9 CSV tables with about 100,000 orders from 2016-2018 (orders, items, customers, sellers, products, payments, reviews, geolocation, category translation). Loaded into SQL Server.
- [Marketing Funnel by Olist](https://www.kaggle.com/datasets/olistbr/marketing-funnel-olist): 2 CSV tables, `leads` (8,000 rows) and `closed_deals` (842 rows). Loaded into BigQuery. The two datasets are linked: lead to deal by `mql_id`, deal to sales by `seller_id`.

**Tools**

| Tool | Used for | Questions |
|------|----------|-----------|
| SQL Server | loading and cleaning the sales tables; GMV, category, region and seller aggregations | 3, 4, 5 and data for 6, 7, 8 |
| BigQuery | funnel analysis: conversion, time to close, deals for activation | 1, 2, 8 |
| Python (pandas, scipy, matplotlib) | statistical tests, distance calculation, joining the two sources, charts | 1, 6, 7, 8 |
| Power BI | two-page dashboard with DAX measures | 2, 3, 4, 5 |

## Notebooks and SQL

| File | Content | Questions |
|------|---------|-----------|
| [`notebooks/01_delivery_reviews.ipynb`](notebooks/01_delivery_reviews.ipynb) | delivery times, late orders, review scores | 6, 7 |
| [`notebooks/02_seller_channels.ipynb`](notebooks/02_seller_channels.ipynb) | lead-to-deal conversion by channel | 1 |
| [`notebooks/03_seller_activation.ipynb`](notebooks/03_seller_activation.ipynb) | seller activation and GMV in the first 90 days | 8 |
| [`sql/`](sql/) 01-04 | data loading, type fixes, duplicate checks, primary keys | |
| [`sql/05_funnel_bigquery.sql`](sql/05_funnel_bigquery.sql) | funnel by channel | 1 |
| [`sql/06_gmv_by_month.sql`](sql/06_gmv_by_month.sql) | GMV and orders by month | 3 |
| [`sql/07_gmv_by_category_and_region.sql`](sql/07_gmv_by_category_and_region.sql) | categories, buyer states, seller states | 4 |
| [`sql/08_seller_concentration.sql`](sql/08_seller_concentration.sql) | GMV by seller decile | 5 |
| [`sql/09_time_to_close.sql`](sql/09_time_to_close.sql) | time from first contact to deal | 2 |
| [`sql/10_seller_activation_data.sql`](sql/10_seller_activation_data.sql) | data for the activation analysis | 8 |

## Limitations

- Data covers 2016-2018. The sales analysis covers January 2017 - August 2018; 2016 and September 2018 are nearly empty.
- Findings show associations, not proven causes.
- No commission, subscription or marketing cost data, so channel profitability is unknown.
- GMV excludes freight and canceled or unavailable orders.
- Order counts by seller state and by category overlap (an order can have several), so they are not summed; shares are based on GMV.
- Seller concentration shows where GMV comes from, not how much would be lost if top sellers left.
- Time to close is based on closed deals only, and differences between channels and business segments were not tested for significance. Medians are exact (for an even number of deals, the mean of the two middle values), so they can end in .5.
- Question 8 uses only deals with a full 90-day window (667 of 842). Activation means at least one order and says nothing about seller quality. The channel is missing for 165 of the 667 deals (`unknown`), small channels were merged, and `paid_search` was singled out after looking at the data (a Bonferroni correction was applied).
