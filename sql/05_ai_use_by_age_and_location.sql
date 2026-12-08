-- 05_ai_use_by_age_and_location.sql
-- Purpose: 2026 AI adoption by business age and by urban vs rural location.
-- Brief link: Which kinds of SMEs are easiest to reach (young? urban?).
-- Source: ai_use.

SELECT CASE WHEN business_group LIKE 'Age of business%' THEN 'Business age'
            ELSE 'Location' END AS dimension,
       replace(business_group, 'Age of business or organization, ', '') AS category,
       value AS pct_2026,
       status
FROM ai_use
WHERE geo = 'Canada'
  AND ref_date = 2026
  AND answer LIKE 'Yes%'
  AND (business_group LIKE 'Age of business%' OR business_group IN ('Urban', 'Rural'))
ORDER BY dimension, pct_2026 DESC;