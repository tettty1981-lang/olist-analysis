-- =============================================================
-- 02_row_counts.sql
-- Перевірка повноти імпорту: кількість рядків у всіх 9 таблицях.
-- Очікувано: orders 99441, order_items 112650, payments 103886,
-- reviews 99224, customers 99441, sellers 3095, products 32951,
-- geolocation 1000163, category_translation 71.
-- Результат: усі значення збігаються.
-- База: olist (SQL Server)
-- =============================================================

USE olist;
GO

SELECT 'orders' AS t, COUNT(*) AS n FROM olist_orders
UNION ALL SELECT 'order_items', COUNT(*) FROM olist_order_items
UNION ALL SELECT 'payments', COUNT(*) FROM olist_order_payments
UNION ALL SELECT 'reviews', COUNT(*) FROM olist_order_reviews
UNION ALL SELECT 'customers', COUNT(*) FROM olist_customers
UNION ALL SELECT 'sellers', COUNT(*) FROM olist_sellers
UNION ALL SELECT 'products', COUNT(*) FROM olist_products
UNION ALL SELECT 'geolocation', COUNT(*) FROM olist_geolocation
UNION ALL SELECT 'category_translation', COUNT(*) FROM product_category_name_translation;