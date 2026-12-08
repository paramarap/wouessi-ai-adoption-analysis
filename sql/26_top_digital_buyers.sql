-- 26_top_digital_buyers.sql
-- Purpose: federal departments publishing the most digital opportunities, and their share
--          of each department's total.
-- Brief link: public-sector client targeting.
-- Source: tenders. Buyer names are inconsistent ("Department of National Defence" vs
-- "Department of National Defence (DND)"), so the bracketed acronym is removed first.

SELECT trim(regexp_replace(buyer, '\s*\(.*\)\s*$', '')) AS buyer_clean,
       COUNT(*) FILTER (WHERE is_digital) AS digital_opportunities,
       COUNT(*) AS all_opportunities,
       ROUND(100.0 * COUNT(*) FILTER (WHERE is_digital) / COUNT(*), 1) AS digital_pct
FROM tenders
WHERE is_latest
GROUP BY buyer_clean
HAVING COUNT(*) FILTER (WHERE is_digital) >= 10
ORDER BY digital_opportunities DESC
LIMIT 15;
