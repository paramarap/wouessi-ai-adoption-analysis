-- 21_tender_market_by_year.sql
-- Purpose: size of the federal opportunity market and its digital share, by fiscal year.
-- Brief link: proposal/RFP generation. How many digital bids per year a firm could chase.
-- Source: tenders. is_latest = one row per solicitation (distinct opportunities).
-- 2026-2027 is a partial year (April to late November).

SELECT fiscal_year,
       COUNT(*) AS opportunities,
       SUM(is_digital::INT) AS digital,
       SUM((is_digital AND is_services)::INT) AS digital_services,
       ROUND(100.0 * SUM(is_digital::INT) / COUNT(*), 1) AS digital_pct
FROM tenders
WHERE is_latest
GROUP BY fiscal_year
ORDER BY fiscal_year;
