-- 09_ai_types_focus_industries.sql
-- Purpose: 2026 AI application mix in Wouessi-adjacent industries (51, 54, 56) vs all industries.
-- Brief link: AI trends in digital services; what peers and clients actually use.
-- Source: ai_use. Shares of AI users within each industry.

SELECT replace(answer, 'Type of AI application used, ', '') AS ai_type,
       MAX(CASE WHEN business_group LIKE '%all industries' THEN value END) AS all_industries,
       MAX(CASE WHEN business_group LIKE '%[51]' THEN value END) AS info_cultural_51,
       MAX(CASE WHEN business_group LIKE '%[54]' THEN value END) AS prof_services_54,
       MAX(CASE WHEN business_group LIKE '%[56]' THEN value END) AS admin_support_56
FROM ai_use
WHERE geo = 'Canada'
  AND ref_date = 2026
  AND answer LIKE 'Type of AI application used%'
GROUP BY answer
ORDER BY prof_services_54 DESC NULLS LAST;