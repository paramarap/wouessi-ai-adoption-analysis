-- 01_ai_use_trend.sql
-- Purpose: national AI adoption rate (all industries, Canada) for 2024, 2025 and 2026.
-- Brief link: AI trends. Headline number for the report.
-- Source: ai_use (CSBC). Value = % of all businesses that used AI in the last 12 months.

SELECT ref_date AS survey_year,
       value    AS pct_using_ai,
       status
FROM ai_use
WHERE geo = 'Canada'
  AND business_group = 'North American Industry Classification System (NAICS), all industries'
  AND answer LIKE 'Yes%'
ORDER BY survey_year;
