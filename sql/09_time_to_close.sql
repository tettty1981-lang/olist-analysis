-- 09_time_to_close.sql
-- Question 2: how long does it take from first contact to a closed deal,
-- and how does it depend on channel and segment?
-- Database: BigQuery (leads, closed_deals)
-- Scope: closed deals only. One deal with won_date before first contact
-- (-2 days) is excluded, leaving 841 deals (max 427 days).
-- The median is the main metric: long deals inflate the average.
-- The median is exact (PERCENTILE_CONT): for an even number of deals it is
-- the mean of the two middle values, so it can end in .5 (for example 14.5).
-- Differences were not tested for statistical significance.

-- A. One row per deal
SELECT
  d.mql_id,
  COALESCE(l.origin, 'unknown') AS origin,
  COALESCE(d.business_segment, 'unknown') AS business_segment,
  l.first_contact_date,
  DATE(d.won_date) AS won_date,
  DATE_DIFF(DATE(d.won_date), l.first_contact_date, DAY) AS days_to_close
FROM `my-educational-progect.Olist.leads` l
JOIN `my-educational-progect.Olist.closed_deals` d
  ON l.mql_id = d.mql_id
WHERE DATE_DIFF(DATE(d.won_date), l.first_contact_date, DAY) >= 0
ORDER BY days_to_close DESC;

-- B. By channel (origin)
-- Result (50+ deals): median 10-15 days, social 30 days.
-- PERCENTILE_CONT is an analytic function in BigQuery (it needs OVER),
-- so DISTINCT collapses the rows to one per channel.
WITH deal_days AS (
  SELECT
    COALESCE(l.origin, 'unknown') AS origin,
    DATE_DIFF(DATE(d.won_date), l.first_contact_date, DAY) AS days_to_close
  FROM `my-educational-progect.Olist.leads` l
  JOIN `my-educational-progect.Olist.closed_deals` d
    ON l.mql_id = d.mql_id
  WHERE DATE_DIFF(DATE(d.won_date), l.first_contact_date, DAY) >= 0
)
SELECT DISTINCT
  origin,
  COUNT(*) OVER (PARTITION BY origin) AS deals,
  PERCENTILE_CONT(days_to_close, 0.5) OVER (PARTITION BY origin) AS median_days,
  ROUND(AVG(days_to_close) OVER (PARTITION BY origin), 1) AS avg_days
FROM deal_days
ORDER BY median_days;

-- C. By business segment, segments with 20+ deals (685 of 841 deals)
-- Result: medians 8-22 days, 10 of 14 segments within 15 days.
WITH deal_days AS (
  SELECT
    COALESCE(d.business_segment, 'unknown') AS segment,
    DATE_DIFF(DATE(d.won_date), l.first_contact_date, DAY) AS days_to_close
  FROM `my-educational-progect.Olist.leads` l
  JOIN `my-educational-progect.Olist.closed_deals` d
    ON l.mql_id = d.mql_id
  WHERE DATE_DIFF(DATE(d.won_date), l.first_contact_date, DAY) >= 0
)
SELECT * FROM (
  SELECT DISTINCT
    segment,
    COUNT(*) OVER (PARTITION BY segment) AS deals,
    PERCENTILE_CONT(days_to_close, 0.5) OVER (PARTITION BY segment) AS median_days,
    ROUND(AVG(days_to_close) OVER (PARTITION BY segment), 1) AS avg_days
  FROM deal_days
)
WHERE deals >= 20
ORDER BY median_days;
