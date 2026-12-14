-- =============================================================
-- 04_primary_keys.sql
-- Створення складених первинних ключів (PK, primary key).
-- Перевірки унікальності пар - у файлі 03_composite_key_checks.sql
-- (усі пари унікальні).
--
-- Порядок для кожної таблиці:
--   1. ALTER COLUMN ... NOT NULL - заборона порожніх значень,
--      бо колонки ключа мають бути заповнені (при імпорті NULL дозволяли)
--   2. GO - відправити зміни на сервер, перш ніж створювати ключ
--      (без GO SQL Server перевіряє весь текст одразу і бачить
--      колонки ще такими, що допускають NULL)
--   3. ADD CONSTRAINT PK_... PRIMARY KEY (...) - створення ключа з двох колонок
--
-- База: olist (SQL Server)
-- =============================================================

USE olist;
GO

-- olist_order_items: order_id + order_item_id
ALTER TABLE olist_order_items ALTER COLUMN order_id      nvarchar(50) NOT NULL;
ALTER TABLE olist_order_items ALTER COLUMN order_item_id tinyint      NOT NULL;
GO
ALTER TABLE olist_order_items
    ADD CONSTRAINT PK_order_items PRIMARY KEY (order_id, order_item_id);
GO

-- olist_order_payments: order_id + payment_sequential
ALTER TABLE olist_order_payments ALTER COLUMN order_id           nvarchar(50) NOT NULL;
ALTER TABLE olist_order_payments ALTER COLUMN payment_sequential tinyint      NOT NULL;
GO
ALTER TABLE olist_order_payments
    ADD CONSTRAINT PK_order_payments PRIMARY KEY (order_id, payment_sequential);
GO

-- olist_order_reviews: review_id + order_id
ALTER TABLE olist_order_reviews ALTER COLUMN review_id nvarchar(50) NOT NULL;
ALTER TABLE olist_order_reviews ALTER COLUMN order_id  nvarchar(50) NOT NULL;
GO
ALTER TABLE olist_order_reviews
    ADD CONSTRAINT PK_reviews PRIMARY KEY (review_id, order_id);
GO
