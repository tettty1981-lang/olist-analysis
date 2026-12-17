-- =============================================================
-- 01_type_conversions_and_cleanup.sql
-- Preparing Olist tables after importing CSV via SSMS Import Flat File.
-- Database: olist (SQL Server)
-- =============================================================

USE olist;
GO

-- -------------------------------------------------------------
-- 1. Converting decimal numbers from text to numeric types
-- Reason: the import wizard reads numbers using the regional settings of
-- Windows (Ukrainian locale, decimal comma) and does not recognise the
-- values with a decimal point from the CSV files
-- ("Input string was not in a correct format").
-- So these columns were imported as nvarchar and are converted here by
-- SQL Server, which always uses the point.
-- ALTER COLUMN is all-or-nothing: if even one value cannot be converted,
-- the column stays unchanged.
-- -------------------------------------------------------------

-- Coordinates: float (floating-point number)
ALTER TABLE olist_geolocation ALTER COLUMN geolocation_lat float;
ALTER TABLE olist_geolocation ALTER COLUMN geolocation_lng float;

-- Money: decimal(10,2) (exact number, 2 decimal places, no rounding errors)
ALTER TABLE olist_order_items    ALTER COLUMN price         decimal(10,2);
ALTER TABLE olist_order_items    ALTER COLUMN freight_value decimal(10,2);
ALTER TABLE olist_order_payments ALTER COLUMN payment_value decimal(10,2);
GO

-- -------------------------------------------------------------
-- 2. Removing the header row from the category translation table
-- Reason: the wizard did not recognise the header row (all columns are
-- text) and loaded the column names as an ordinary data row.
-- LIKE '%...' accounts for a possible invisible service character
-- at the start of the file.
-- -------------------------------------------------------------

DELETE FROM product_category_name_translation
WHERE product_category_name LIKE '%product_category_name';
GO

-- -------------------------------------------------------------
-- 3. Check: actual types of the converted columns
-- INFORMATION_SCHEMA.COLUMNS is a standard system view
-- describing all columns of the database.
-- Expected: float for coordinates, decimal for money.
-- -------------------------------------------------------------

SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE, NUMERIC_PRECISION, NUMERIC_SCALE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE COLUMN_NAME IN ('geolocation_lat', 'geolocation_lng',
                      'price', 'freight_value', 'payment_value')
ORDER BY TABLE_NAME, COLUMN_NAME;
