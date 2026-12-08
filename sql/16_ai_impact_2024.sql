-- 16_ai_impact_2024.sql
-- Purpose: how AI affected tasks and headcount at AI-using businesses, all sizes vs small firms.
-- Brief link: framing AI as augmentation (not job cuts) when pitching SMEs.
-- Source: ai_impact_2024. Each question's levels sum to about 100.

SELECT answer AS question,
       level,
       MAX(CASE WHEN business_group LIKE '%all employment sizes' THEN value END) AS all_sizes,
       MAX(CASE WHEN business_group = '1 to 4 employees'  THEN value END) AS size_1_4,
       MAX(CASE WHEN business_group = '5 to 19 employees' THEN value END) AS size_5_19
FROM ai_impact_2024
WHERE geo = 'Canada'
GROUP BY answer, level
ORDER BY question, all_sizes DESC;
