
-- 09_time_to_close.sql
-- Question 2: how long does it take from first contact to a closed deal,
-- and how does it depend on channel and segment?
-- Database: BigQuery (leads, closed_deals)
-- Scope: closed deals only. One deal with won_date before first contact
-- (-2 days) is excluded, leaving 841 deals (max 427 days).
-- The median is the main metric: long deals inflate the average.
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
SELECT
  COALESCE(l.origin, 'unknown') AS origin,
  COUNT(*) AS deals,
  APPROX_QUANTILES(DATE_DIFF(DATE(d.won_date), l.first_contact_date, DAY), 2)[OFFSET(1)] AS median_days,
  ROUND(AVG(DATE_DIFF(DATE(d.won_date), l.first_contact_date, DAY)), 1) AS avg_days
FROM `my-educational-progect.Olist.leads` l
JOIN `my-educational-progect.Olist.closed_deals` d
  ON l.mql_id = d.mql_id
WHERE DATE_DIFF(DATE(d.won_date), l.first_contact_date, DAY) >= 0
GROUP BY origin
ORDER BY median_days;
 
-- C. By business segment, segments with 20+ deals (685 of 841 deals)
-- Result: medians 6-22 days, 11 of 14 segments within 15 days.
SELECT
  COALESCE(d.business_segment, 'unknown') AS segment,
  COUNT(*) AS deals,
  APPROX_QUANTILES(DATE_DIFF(DATE(d.won_date), l.first_contact_date, DAY), 2)[OFFSET(1)] AS median_days,
  ROUND(AVG(DATE_DIFF(DATE(d.won_date), l.first_contact_date, DAY)), 1) AS avg_days
FROM `my-educational-progect.Olist.leads` l
JOIN `my-educational-progect.Olist.closed_deals` d
  ON l.mql_id = d.mql_id
WHERE DATE_DIFF(DATE(d.won_date), l.first_contact_date, DAY) >= 0
GROUP BY segment
HAVING COUNT(*) >= 20
ORDER BY median_days;