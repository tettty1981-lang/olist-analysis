-- =============================================================
-- 03_composite_key_checks.sql
-- Checks before creating composite primary keys (PK) for the tables
-- olist_order_items, olist_order_payments and olist_order_reviews.
--
-- Why: in these tables order_id repeats (one order has several items,
-- payments or reviews), so the key can only be a pair of columns.
-- A key can be created only if the pair is unique.
--
-- How the uniqueness of a pair is checked:
--   GROUP BY <pair of columns>  - groups rows with the same pair of values
--   COUNT(*)                    - counts the rows in each group
--   HAVING COUNT(*) > 1         - keeps only the groups with repeats
--   An empty result = the pair is unique, the key can be created.
--
-- Database: olist (SQL Server)
-- =============================================================

USE olist;
GO

-- -------------------------------------------------------------
-- 1. olist_order_items
-- An item in an order is identified by the pair order_id + order_item_id
-- (order_item_id is the sequence number of the item in the order: 1, 2, 3...)
-- -------------------------------------------------------------

-- Результат: порожньо, пара унікальна
SELECT order_id, order_item_id, COUNT(*) AS cnt
FROM olist_order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

-- -------------------------------------------------------------
-- 2. olist_order_payments
-- A payment is identified by the pair order_id + payment_sequential
-- (payment_sequential is the sequence number of the payment in the order)
-- -------------------------------------------------------------

-- Результат: порожньо, пара унікальна
SELECT order_id, payment_sequential, COUNT(*) AS cnt
FROM olist_order_payments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;

-- -------------------------------------------------------------
-- 3. olist_order_reviews
-- One review per order is expected, but the data has exceptions,
-- so there are three checks here.
-- -------------------------------------------------------------

-- 3.1. Is the pair review_id + order_id unique
-- Result: empty, the pair is unique
SELECT review_id, order_id, COUNT(*) AS cnt
FROM olist_order_reviews
GROUP BY review_id, order_id
HAVING COUNT(*) > 1;

-- 3.2. How many review_id values are linked to several orders
-- The inner query finds the review_id values that repeat;
-- the outer query counts them. x is the required alias of the subquery.
-- Result: 789
-- Likely reason: one survey per purchase that the system split
-- into several orders (different sellers).
SELECT COUNT(*) AS duplicate_review_ids
FROM (
    SELECT review_id
    FROM olist_order_reviews
    GROUP BY review_id
    HAVING COUNT(*) > 1
) x;

-- 3.3. How many orders have more than one review
-- Result: 547
-- Conclusion for the analysis: for these orders one review has to be
-- chosen (for example, the latest by review_answer_timestamp),
-- otherwise they would be counted several times in the average score.
SELECT COUNT(*) AS orders_with_multiple_reviews
FROM (
    SELECT order_id
    FROM olist_order_reviews
    GROUP BY order_id
    HAVING COUNT(*) > 1
) x;
GO

-- -------------------------------------------------------------
-- Summary
-- All three pairs are unique:
--   olist_order_items    -> order_id + order_item_id
--   olist_order_payments -> order_id + payment_sequential
--   olist_order_reviews  -> review_id + order_id
-- The keys are created in the file 04_primary_keys.sql.
-- -------------------------------------------------------------
