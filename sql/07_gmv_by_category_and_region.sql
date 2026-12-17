-- =============================================================
-- 07_gmv_by_category_and_region.sql
-- Question 4: which categories, buyer states and seller states bring
-- the most GMV, and does the geography of demand match the geography
-- of sellers?
-- GMV = sum of price (freight_value excluded) over orders with any
-- status except canceled and unavailable.
-- Period: 2017-01 to 2018-08, same as in 06_gmv_by_month.sql.
-- gmv_share_pct = share of the total GMV for the period
-- (all categories / all states).
-- Database: olist (SQL Server)
-- =============================================================

USE olist;
GO

-- -------------------------------------------------------------
-- A. Top 10 categories by GMV
-- LEFT JOIN keeps items with no category or no translation:
-- COALESCE takes the English name, then the Portuguese one, then 'unknown'.
-- The share is calculated from the GMV of all categories, not only the
-- top 10: the window function is evaluated before TOP.
-- orders_count: an order with items from several categories is counted
-- in each category, so do not sum it across categories.
-- -------------------------------------------------------------

SELECT TOP 10
    COALESCE(t.product_category_name_english,
             p.product_category_name, 'unknown')                    AS category,
    COUNT(DISTINCT o.order_id)                                      AS orders_count,
    SUM(i.price)                                                    AS gmv,
    CAST(100.0 * SUM(i.price) / SUM(SUM(i.price)) OVER ()
         AS decimal(5,2))                                           AS gmv_share_pct
FROM olist_orders o
JOIN olist_order_items i ON i.order_id = o.order_id
LEFT JOIN olist_products p ON p.product_id = i.product_id
LEFT JOIN product_category_name_translation t
       ON t.product_category_name = p.product_category_name
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01'
GROUP BY COALESCE(t.product_category_name_english,
                  p.product_category_name, 'unknown')
ORDER BY gmv DESC;
GO

-- -------------------------------------------------------------
-- B. GMV by buyer state
-- SUM() OVER () gives the total across all states, used for the share.
-- -------------------------------------------------------------

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id)                                      AS orders_count,
    SUM(i.price)                                                    AS gmv,
    CAST(100.0 * SUM(i.price) / SUM(SUM(i.price)) OVER ()
         AS decimal(5,2))                                           AS gmv_share_pct
FROM olist_orders o
JOIN olist_customers   c ON c.customer_id = o.customer_id
JOIN olist_order_items i ON i.order_id    = o.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01'
GROUP BY c.customer_state
ORDER BY gmv DESC;
GO

-- -------------------------------------------------------------
-- C. GMV by seller state
-- Same calculation as in B, but the state comes from the sellers table
-- (joined through seller_id from olist_order_items).
-- orders_count: an order with items from sellers in different states
-- is counted in each of those states, so do not sum it across states.
-- -------------------------------------------------------------

SELECT
    s.seller_state,
    COUNT(DISTINCT o.order_id)                                      AS orders_count,
    SUM(i.price)                                                    AS gmv,
    CAST(100.0 * SUM(i.price) / SUM(SUM(i.price)) OVER ()
         AS decimal(5,2))                                           AS gmv_share_pct
FROM olist_orders o
JOIN olist_order_items i ON i.order_id  = o.order_id
JOIN olist_sellers     s ON s.seller_id = i.seller_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01'
GROUP BY s.seller_state
ORDER BY gmv DESC;
GO

-- -------------------------------------------------------------
-- D. Control totals for the README findings
-- Same filters and period as in blocks A-C.
-- Results (verified): D1 = 63.36, D2 = 91.94, D3 = 62.41, D4 = 71.18
-- -------------------------------------------------------------

-- D1. Share of GMV of the three largest buyer states
WITH by_state AS (
    SELECT c.customer_state,
           SUM(i.price) AS gmv,
           ROW_NUMBER() OVER (ORDER BY SUM(i.price) DESC) AS rn
    FROM olist_orders o
    JOIN olist_customers   c ON c.customer_id = o.customer_id
    JOIN olist_order_items i ON i.order_id    = o.order_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
      AND o.order_purchase_timestamp >= '2017-01-01'
      AND o.order_purchase_timestamp <  '2018-09-01'
    GROUP BY c.customer_state
)
SELECT CAST(100.0 * SUM(CASE WHEN rn <= 3 THEN gmv END) / SUM(gmv)
            AS decimal(5,2)) AS top3_buyer_states_share_pct
FROM by_state;
GO

-- D2. Share of GMV of the five largest seller states
WITH by_state AS (
    SELECT s.seller_state,
           SUM(i.price) AS gmv,
           ROW_NUMBER() OVER (ORDER BY SUM(i.price) DESC) AS rn
    FROM olist_orders o
    JOIN olist_order_items i ON i.order_id  = o.order_id
    JOIN olist_sellers     s ON s.seller_id = i.seller_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
      AND o.order_purchase_timestamp >= '2017-01-01'
      AND o.order_purchase_timestamp <  '2018-09-01'
    GROUP BY s.seller_state
)
SELECT CAST(100.0 * SUM(CASE WHEN rn <= 5 THEN gmv END) / SUM(gmv)
            AS decimal(5,2)) AS top5_seller_states_share_pct
FROM by_state;
GO

-- D3. Share of GMV of the ten largest categories
WITH by_category AS (
    SELECT COALESCE(t.product_category_name_english,
                    p.product_category_name, 'unknown') AS category,
           SUM(i.price) AS gmv,
           ROW_NUMBER() OVER (ORDER BY SUM(i.price) DESC) AS rn
    FROM olist_orders o
    JOIN olist_order_items i ON i.order_id = o.order_id
    LEFT JOIN olist_products p ON p.product_id = i.product_id
    LEFT JOIN product_category_name_translation t
           ON t.product_category_name = p.product_category_name
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
      AND o.order_purchase_timestamp >= '2017-01-01'
      AND o.order_purchase_timestamp <  '2018-09-01'
    GROUP BY COALESCE(t.product_category_name_english,
                      p.product_category_name, 'unknown')
)
SELECT CAST(100.0 * SUM(CASE WHEN rn <= 10 THEN gmv END) / SUM(gmv)
            AS decimal(5,2)) AS top10_categories_share_pct
FROM by_category;
GO

-- D4. Share of orders that contain an item from a seller in SP
SELECT CAST(100.0 * COUNT(DISTINCT CASE WHEN s.seller_state = 'SP'
                                        THEN o.order_id END)
            / COUNT(DISTINCT o.order_id) AS decimal(5,2)) AS orders_with_sp_seller_pct
FROM olist_orders o
JOIN olist_order_items i ON i.order_id  = o.order_id
JOIN olist_sellers     s ON s.seller_id = i.seller_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01';
GO