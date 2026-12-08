-- 12_reasons_not_planning.sql
-- Purpose: why businesses with no AI plans are not planning to use it, 2024 vs 2025.
-- Brief link: SME barriers.
-- Source: ai_reasons. Value = % of businesses with NO plans (documented base).

SELECT answer AS reason,
       MAX(CASE WHEN ref_date = 2024 THEN value END) AS pct_2024,
       MAX(CASE WHEN ref_date = 2025 THEN value END) AS pct_2025,
       MAX(CASE WHEN ref_date = 2025 THEN status END) AS status_2025
FROM ai_reasons
WHERE geo = 'Canada'
  AND business_group = 'North American Industry Classification System (NAICS), all industries'
GROUP BY answer
ORDER BY pct_2025 DESC;