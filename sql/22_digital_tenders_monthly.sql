-- 22_digital_tenders_monthly.sql
-- Purpose: digital opportunities published per month, to show the steady flow (and peaks)
--          a proposal team has to keep up with.
-- Brief link: proposal/RFP generation workload.
-- Source: tenders.

SELECT date_trunc('month', publication_date) AS month,
       COUNT(*) AS digital_opportunities,
       SUM(is_services::INT) AS digital_services
FROM tenders
WHERE is_latest
  AND is_digital
GROUP BY month
ORDER BY month;
