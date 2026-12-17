-- =============================================================
-- 04_primary_keys.sql
-- Creating composite primary keys (PK).
-- The checks that the pairs are unique are in the file
-- 03_composite_key_checks.sql (all pairs are unique).
--
-- Order of steps for each table:
--   1. ALTER COLUMN ... NOT NULL - forbid empty values,
--      because the key columns must be filled in (NULL was allowed
--      during the import)
--   2. GO - send the changes to the server before creating the key
--      (without GO, SQL Server checks the whole text at once and still
--      sees the columns as nullable)
--   3. ADD CONSTRAINT PK_... PRIMARY KEY (...) - create the key
--      from two columns
--
-- Database: olist (SQL Server)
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
