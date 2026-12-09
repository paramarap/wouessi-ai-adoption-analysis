-- 02_ai_use_by_industry.sql
-- Purpose: AI adoption by industry, 2024 vs 2026, with the change in percentage points.
-- Brief link: AI trends; where Wouessi's own sector (51, 54, 56) sits against others.
-- Source: ai_use. Industry rows are the only labels with a [NAICS] code in brackets.

SELECT business_group AS industry,
       MAX(CASE WHEN ref_date = 2024 THEN value END) AS pct_2024,
       MAX(CASE WHEN ref_date = 2026 THEN value END) AS pct_2026,
       ROUND(MAX(CASE WHEN ref_date = 2026 THEN value END)
           - MAX(CASE WHEN ref_date = 2024 THEN value END), 1) AS change_pts,
       MAX(CASE WHEN ref_date = 2026 THEN status END) AS status_2026,
       business_group LIKE '%[51]%' OR business_group LIKE '%[54]%'
           OR business_group LIKE '%[56]%' AS is_focus_industry
FROM ai_use
WHERE geo = 'Canada'
  AND answer LIKE 'Yes%'
  AND business_group LIKE '%[%]%'
GROUP BY business_group
ORDER BY pct_2026 DESC;
