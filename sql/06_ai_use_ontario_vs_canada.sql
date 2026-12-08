-- 06_ai_use_ontario_vs_canada.sql
-- Purpose: compare Ontario (Wouessi's home market) with Canada, all industries and sector 54.
-- Brief link: local market context for a Toronto-based firm.
-- Source: ai_use.

SELECT business_group,
       ref_date AS survey_year,
       MAX(CASE WHEN geo = 'Canada'  THEN value END) AS canada,
       MAX(CASE WHEN geo = 'Ontario' THEN value END) AS ontario,
       MAX(CASE WHEN geo = 'Ontario' THEN status END) AS ontario_status
FROM ai_use
WHERE answer LIKE 'Yes%'
  AND geo IN ('Canada', 'Ontario')
  AND business_group IN ('North American Industry Classification System (NAICS), all industries',
                         'Professional, scientific and technical services [54]')
GROUP BY business_group, ref_date
ORDER BY business_group, survey_year;