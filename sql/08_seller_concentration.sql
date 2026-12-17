-- 08_seller_concentration.sql
-- Question 5: how much do sales depend on the largest sellers?
-- GMV = sum of price (freight_value excluded) for orders with any
-- status except canceled and unavailable.
-- Period: 2017-01 - 2018-08
-- Method: sellers are ranked by GMV and split into 10 groups with NTILE(10).
-- gmv_share_pct = group GMV / total GMV * 100
-- Result: the top 10% of sellers (303 of 3029) generate 67.38% of GMV;
-- the top 20% generate 82.51%.
-- Database: olist (SQL Server)

USE olist;
GO

-- Step 1: GMV per seller
WITH seller_gmv AS (
    SELECT i.seller_id,
    SUM(i.price) AS gmv      
    FROM olist_orders o                
        JOIN olist_order_items i ON i.order_id = o.order_id   
    WHERE o.order_status NOT IN ('canceled', 'unavailable')  
        AND o.order_purchase_timestamp >= '2017-01-01'
        AND o.order_purchase_timestamp <  '2018-09-01'     
    GROUP BY i.seller_id
),
-- Step 2: split sellers into 10 groups, group 1 = largest GMV
seller_deciles AS (
    SELECT seller_id, gmv, NTILE(10) OVER (ORDER BY gmv DESC) AS decile
    FROM seller_gmv
)
-- Step 3: GMV and share of each group
SELECT decile,
       COUNT(*) AS sellers,
       SUM(gmv) AS gmv,
       CAST(100.0 * SUM(gmv) / SUM(SUM(gmv)) OVER ()
         AS decimal(5,2)) AS gmv_share_pct
FROM seller_deciles
GROUP BY decile
ORDER BY decile;
GO