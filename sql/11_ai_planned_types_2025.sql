-- 11_ai_planned_types_2025.sql
-- Purpose: which AI applications planners intend to adopt (2025), compared with 2024 plans.
-- Brief link: AI trends; which services Wouessi should be ready to deliver next.
-- Source: ai_plans. Type values are % of businesses that plan to use AI (documented).

SELECT replace(answer, 'Type of artificial intelligence (AI) application planned to use, ', '') AS ai_type,
       MAX(CASE WHEN ref_date = 2024 THEN value END) AS pct_of_planners_2024,
       MAX(CASE WHEN ref_date = 2025 THEN value END) AS pct_of_planners_2025,
       MAX(CASE WHEN ref_date = 2025 THEN status END) AS status_2025
FROM ai_plans
WHERE geo = 'Canada'
  AND business_group = 'North American Industry Classification System (NAICS), all industries'
  AND answer LIKE 'Type of artificial intelligence (AI) application planned%'
GROUP BY answer
ORDER BY pct_of_planners_2025 DESC;