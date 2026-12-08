-- 13_barriers_2026_by_size.sql
-- Purpose: 2026 barriers limiting AI use, compared across employee sizes.
-- Brief link: SME barriers. Which barriers Wouessi's offer must address for small firms.
-- Source: ai_barriers_2026. Base not documented (probably all businesses).
-- Do NOT put on the same chart as query 12 (different question and base).

SELECT answer AS barrier,
       MAX(CASE WHEN business_group LIKE '%all employment sizes' THEN value END) AS all_sizes,
       MAX(CASE WHEN business_group = '1 to 4 employees'      THEN value END) AS size_1_4,
       MAX(CASE WHEN business_group = '5 to 19 employees'     THEN value END) AS size_5_19,
       MAX(CASE WHEN business_group = '20 to 99 employees'    THEN value END) AS size_20_99,
       MAX(CASE WHEN business_group = '100 or more employees' THEN value END) AS size_100_plus
FROM ai_barriers_2026
WHERE geo = 'Canada'
GROUP BY answer
ORDER BY all_sizes DESC;
