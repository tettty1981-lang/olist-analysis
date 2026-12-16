-- =============================================================
-- 06_gmv_by_month.sql
-- Питання 3: як змінювалися GMV і кількість замовлень по місяцях?
-- GMV = сума price (без freight_value) по замовленнях,
-- крім статусів canceled та unavailable.
-- Період: 2017-01 — 2018-08 (20 повних місяців). Дані 2016 року і
-- вересня 2018 майже порожні (1-290 замовлень на місяць), тому виключені.
-- Замовлення рахуємо через COUNT(DISTINCT), бо в одному замовленні
-- може бути кілька товарів.
-- База: olist (SQL Server)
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
