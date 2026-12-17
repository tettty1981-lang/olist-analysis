-- =============================================================
-- 06_gmv_by_month.sql
-- Question 3: how did GMV and the number of orders change month by month?
-- GMV = sum of price (freight_value excluded) over orders with any
-- status except canceled and unavailable.
-- Period: 2017-01 to 2018-08 (20 full months). 2016 and September 2018
-- are almost empty (1-290 orders a month), so they are excluded.
-- Orders are counted with COUNT(DISTINCT) because one order
-- can contain several items.
-- Database: olist (SQL Server)
-- =============================================================

USE olist;
GO

SELECT
    DATEFROMPARTS(YEAR(o.order_purchase_timestamp),
                  MONTH(o.order_purchase_timestamp), 1)      AS month,
    COUNT(DISTINCT o.order_id)                               AS orders_count,
    SUM(i.price)                                             AS gmv,
    CAST(SUM(i.price) / COUNT(DISTINCT o.order_id)
         AS decimal(10,2))                                   AS avg_order_value
FROM olist_orders o
JOIN olist_order_items i ON i.order_id = o.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01'
GROUP BY DATEFROMPARTS(YEAR(o.order_purchase_timestamp),
                       MONTH(o.order_purchase_timestamp), 1)
ORDER BY month;