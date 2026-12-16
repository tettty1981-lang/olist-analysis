-- =============================================================
-- 07_gmv_by_category_and_region.sql
-- Питання 4: які категорії, штати покупців і штати продавців дають
-- найбільше GMV і чи збігається географія попиту з географією продавців?
-- GMV = сума price (без freight_value), без статусів canceled та unavailable.
-- Період: 2017-01 — 2018-08, як у 06_gmv_by_month.sql.
-- gmv_share_pct = частка у загальному GMV за період (усі категорії / усі штати).
-- База: olist (SQL Server)
-- =============================================================

USE olist;
GO

-- -------------------------------------------------------------
-- A. Топ-10 категорій за GMV
-- LEFT JOIN, щоб не втратити товари без категорії або без перекладу:
-- COALESCE бере англійську назву, інакше португальську, інакше 'unknown'.
-- Частка рахується від GMV усіх категорій, а не лише топ-10:
-- віконна функція виконується до TOP.
-- orders_count: замовлення з товарами різних категорій рахується
-- в кожній категорії, тому суму по категоріях не брати.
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
-- B. GMV за штатом покупця
-- SUM() OVER () дає загальну суму по всіх штатах для розрахунку частки.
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
-- C. GMV за штатом продавця
-- Той самий розрахунок, що в B, але штат беремо з таблиці продавців
-- (зв'язок через seller_id з olist_order_items).
-- orders_count: замовлення з товарами продавців із різних штатів
-- рахується в кожному з цих штатів, тому суму по штатах не брати.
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