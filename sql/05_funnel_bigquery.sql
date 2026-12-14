-- Question 1: lead-to-deal conversion by channel (BigQuery)
SELECT IFNULL(NULLIF(l.origin, ''), 'unknown') AS channel,
       COUNT(*) AS leads,
       COUNT(c.mql_id) AS deals
FROM `my-educational-progect.Olist.leads` AS l
LEFT JOIN `my-educational-progect.Olist.closed_deals` AS c
  ON c.mql_id = l.mql_id
GROUP BY channel
ORDER BY leads DESC;
