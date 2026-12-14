-- =============================================================
-- 01_type_conversions_and_cleanup.sql
-- Підготовка таблиць Olist після імпорту CSV через SSMS Import Flat File.
-- База: olist (SQL Server)
-- =============================================================

USE olist;
GO

-- -------------------------------------------------------------
-- 1. Перетворення дробових чисел з тексту на числові типи
-- Причина: майстер імпорту читає числа за регіональними налаштуваннями
-- Windows (українська локаль, десяткова кома) і не розпізнає значення
-- з десятковою крапкою з CSV ("Input string was not in a correct format").
-- Тому ці колонки імпортовано як nvarchar, а тут перетворено засобами
-- SQL Server, який завжди використовує крапку.
-- ALTER COLUMN працює за принципом "все або нічого": якщо хоч одне
-- значення не перетвориться, колонка залишиться без змін.
-- -------------------------------------------------------------

-- Координати: float (дробове число з плаваючою комою)
ALTER TABLE olist_geolocation ALTER COLUMN geolocation_lat float;
ALTER TABLE olist_geolocation ALTER COLUMN geolocation_lng float;

-- Гроші: decimal(10,2) (точне число, 2 знаки після коми, без похибок округлення)
ALTER TABLE olist_order_items    ALTER COLUMN price         decimal(10,2);
ALTER TABLE olist_order_items    ALTER COLUMN freight_value decimal(10,2);
ALTER TABLE olist_order_payments ALTER COLUMN payment_value decimal(10,2);
GO

-- -------------------------------------------------------------
-- 2. Видалення рядка із заголовками в перекладі категорій
-- Причина: майстер не розпізнав рядок заголовків (усі колонки текстові)
-- і завантажив назви колонок як звичайний рядок даних.
-- LIKE '%...' враховує можливий невидимий службовий символ
-- на початку файлу.
-- -------------------------------------------------------------

DELETE FROM product_category_name_translation
WHERE product_category_name LIKE '%product_category_name';
GO

-- -------------------------------------------------------------
-- 3. Контроль: фактичні типи перетворених колонок
-- INFORMATION_SCHEMA.COLUMNS - стандартне службове представлення
-- з описом усіх колонок бази.
-- Очікувано: float для координат, decimal для грошей.
-- -------------------------------------------------------------

SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE, NUMERIC_PRECISION, NUMERIC_SCALE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE COLUMN_NAME IN ('geolocation_lat', 'geolocation_lng',
                      'price', 'freight_value', 'payment_value')
ORDER BY TABLE_NAME, COLUMN_NAME;
