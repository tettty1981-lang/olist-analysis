-- 10_seller_activation_data.sql
-- Question 8: which acquisition channels bring sellers who start selling
-- more often, and how much GMV do they generate in the 90 days after the deal?
-- Two sources: part A (BigQuery) returns closed deals with their channel,
-- part B (SQL Server) returns orders per seller. The two results are
-- joined in Python (pandas) by seller_id.
-- The 90-day window is applied in Python: from won_date (inclusive)
-- to won_date + 90 days (exclusive). Only deals with won_date <= 2018-06-03
-- have a full window, because the orders data ends on 2018-08-31.
-- GMV = sum of price (freight_value excluded), orders with status
-- canceled and unavailable excluded.

-- =============================================================
-- A. BigQuery: one row per closed deal with its channel
-- Result: 842 deals, 842 unique sellers, won_date from 2017-12-05
-- to 2018-11-14, 667 deals with won_date <= 2018-06-03.
-- =============================================================

SELECT
  d.seller_id,
  COALESCE(l.origin, 'unknown') AS origin,
  DATE(d.won_date) AS won_date
FROM `my-educational-progect.Olist.closed_deals` d
LEFT JOIN `my-educational-progect.Olist.leads` l
  ON l.mql_id = d.mql_id;

-- =============================================================
-- B. SQL Server: GMV per seller and order
-- The lower bound 2017-12-05 is the earliest won_date.
-- Result: 58,988 rows.
-- Database: olist (SQL Server)
-- =============================================================

USE olist;
GO

SELECT i.seller_id,
       o.order_id,
       CAST(o.order_purchase_timestamp AS date) AS order_date,
       SUM(i.price)                             AS order_gmv
FROM olist_orders o
JOIN olist_order_items i ON i.order_id = o.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND o.order_purchase_timestamp >= '2017-12-05'
  AND o.order_purchase_timestamp <  '2018-09-01'
GROUP BY i.seller_id, o.order_id, CAST(o.order_purchase_timestamp AS date);
GO
