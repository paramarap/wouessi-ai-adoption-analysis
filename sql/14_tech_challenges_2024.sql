-- 14_tech_challenges_2024.sql
-- Purpose: rank technology adoption challenges by the share calling them somewhat or
--          extremely challenging (a "top-2 box" score), 2024.
-- Brief link: SME barriers; integration and consultant-related challenges matter for Wouessi.
-- Source: tech_challenges_2024 (answer = challenge, level = extent).

SELECT answer AS challenge,
       ROUND(SUM(CASE WHEN level IN ('somewhat challenging', 'extremely challenging')
                      THEN value END), 1) AS pct_challenging,
       MAX(CASE WHEN level = 'extremely challenging' THEN value END) AS pct_extremely,
       MAX(CASE WHEN level = 'not relevant' THEN value END) AS pct_not_relevant
FROM tech_challenges_2024
WHERE geo = 'Canada'
  AND business_group = 'North American Industry Classification System (NAICS), all industries'
GROUP BY answer
ORDER BY pct_challenging DESC;
