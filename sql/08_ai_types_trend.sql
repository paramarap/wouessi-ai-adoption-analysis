-- 08_ai_types_trend.sql
-- Purpose: how the mix of AI applications changed 2024 to 2026 (share of AI users).
-- Brief link: AI trends. Did LLMs and text tools grow faster than older AI types?
-- Source: ai_use. Grade B values in 2024/2025: treat small changes as noise.

SELECT replace(answer, 'Type of AI application used, ', '') AS ai_type,
       MAX(CASE WHEN ref_date = 2024 THEN value END) AS pct_2024,
       MAX(CASE WHEN ref_date = 2025 THEN value END) AS pct_2025,
       MAX(CASE WHEN ref_date = 2026 THEN value END) AS pct_2026,
       ROUND(MAX(CASE WHEN ref_date = 2026 THEN value END)
           - MAX(CASE WHEN ref_date = 2024 THEN value END), 1) AS change_pts
FROM ai_use
WHERE geo = 'Canada'
  AND business_group = 'North American Industry Classification System (NAICS), all industries'
  AND answer LIKE 'Type of AI application used%'
GROUP BY answer
ORDER BY change_pts DESC;