-- 07_ai_types_2026.sql
-- Purpose: which AI applications are used in 2026, as a share of AI users AND of all businesses.
-- Brief link: AI trends; content automation (text analytics, LLMs, chatbots, marketing automation).
-- Source: ai_use. Type values are shares of AI users (inferred, see data_dictionary 3.4),
-- so share of all firms = type share x overall use rate / 100 (an estimate).

WITH base AS (
    SELECT *
    FROM ai_use
    WHERE geo = 'Canada'
      AND ref_date = 2026
      AND business_group = 'North American Industry Classification System (NAICS), all industries'
),
use_rate AS (
    SELECT value AS pct_using_ai FROM base WHERE answer LIKE 'Yes%'
)
SELECT replace(b.answer, 'Type of AI application used, ', '') AS ai_type,
       b.value AS pct_of_ai_users,
       ROUND(b.value * u.pct_using_ai / 100, 1) AS est_pct_of_all_firms,
       b.status
FROM base b
CROSS JOIN use_rate u
WHERE b.answer LIKE 'Type of AI application used%'
ORDER BY pct_of_ai_users DESC;