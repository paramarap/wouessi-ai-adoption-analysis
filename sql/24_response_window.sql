-- 24_response_window.sql
-- Purpose: how much time bidders get to respond (publication to closing), digital vs all.
-- Brief link: proposal/RFP generation. Short windows are the case for proposal automation.
-- Source: tenders. response_days is empty when the dates were invalid.

SELECT CASE WHEN is_digital THEN 'Digital' ELSE 'Non-digital' END AS segment,
       COUNT(response_days) AS opportunities,
       quantile_cont(response_days, 0.25) AS p25_days,
       MEDIAN(response_days) AS median_days,
       quantile_cont(response_days, 0.75) AS p75_days,
       ROUND(100.0 * COUNT(*) FILTER (WHERE response_days < 15) / COUNT(response_days), 1)
           AS pct_under_15_days
FROM tenders
WHERE is_latest
  AND notice_type LIKE 'Request for Proposal%'
GROUP BY segment
ORDER BY segment;
