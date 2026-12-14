-- =============================================================
-- 03_composite_key_checks.sql
-- Перевірки перед створенням складених первинних ключів (PK, primary key)
-- для таблиць olist_order_items, olist_order_payments, olist_order_reviews.
--
-- Навіщо: у цих таблицях order_id повторюється (одне замовлення має
-- кілька товарів, платежів або відгуків), тож ключем може бути лише
-- пара колонок. Ключ можна створити тільки тоді, коли пара унікальна.
--
-- Логіка перевірки унікальності пари:
--   GROUP BY <пара колонок>  - групує рядки з однаковою парою значень
--   COUNT(*)                 - рахує рядки в кожній групі
--   HAVING COUNT(*) > 1      - залишає лише групи з повторами
--   Порожній результат = пара унікальна, ключ створювати можна.
--
-- База: olist (SQL Server)
-- =============================================================

USE olist;
GO

-- -------------------------------------------------------------
-- 1. olist_order_items
-- Товар у замовленні визначається парою order_id + order_item_id
-- (order_item_id - порядковий номер товару в замовленні: 1, 2, 3...)
-- -------------------------------------------------------------

-- Результат: порожньо, пара унікальна
SELECT order_id, order_item_id, COUNT(*) AS cnt
FROM olist_order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

-- -------------------------------------------------------------
-- 2. olist_order_payments
-- Платіж визначається парою order_id + payment_sequential
-- (payment_sequential - порядковий номер платежу в замовленні)
-- -------------------------------------------------------------

-- Результат: порожньо, пара унікальна
SELECT order_id, payment_sequential, COUNT(*) AS cnt
FROM olist_order_payments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;

-- -------------------------------------------------------------
-- 3. olist_order_reviews
-- Очікувано один відгук на замовлення, але в даних є винятки,
-- тому тут три перевірки.
-- -------------------------------------------------------------

-- 3.1. Чи унікальна пара review_id + order_id
-- Результат: порожньо, пара унікальна
SELECT review_id, order_id, COUNT(*) AS cnt
FROM olist_order_reviews
GROUP BY review_id, order_id
HAVING COUNT(*) > 1;

-- 3.2. Скільки review_id прив'язані до кількох замовлень
-- Внутрішній запит знаходить review_id, що повторюються;
-- зовнішній рахує, скільки їх. x - обов'язкове ім'я підзапиту.
-- Результат: 789
-- Ймовірна причина: одна анкета на покупку, яку система розбила
-- на кілька замовлень (різні продавці).
SELECT COUNT(*) AS duplicate_review_ids
FROM (
    SELECT review_id
    FROM olist_order_reviews
    GROUP BY review_id
    HAVING COUNT(*) > 1
) x;

-- 3.3. Скільки замовлень мають більше одного відгуку
-- Результат: 547
-- Висновок для аналізу: для цих замовлень треба обирати один відгук
-- (наприклад, найпізніший за review_answer_timestamp), інакше вони
-- враховуватимуться в середній оцінці кілька разів.
SELECT COUNT(*) AS orders_with_multiple_reviews
FROM (
    SELECT order_id
    FROM olist_order_reviews
    GROUP BY order_id
    HAVING COUNT(*) > 1
) x;
GO

-- -------------------------------------------------------------
-- Підсумок
-- Усі три пари унікальні:
--   olist_order_items    -> order_id + order_item_id
--   olist_order_payments -> order_id + payment_sequential
--   olist_order_reviews  -> review_id + order_id
-- Ключі створено у файлі 04_primary_keys.sql.
-- -------------------------------------------------------------
