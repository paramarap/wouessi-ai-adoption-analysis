-- 04_ai_use_by_org_type.sql
-- Purpose: AI adoption for private businesses, non-profits and government agencies, 2024 to 2026.
-- Brief link: Wouessi serves nonprofits and public clients, not only businesses.
-- Source: ai_use.

SELECT business_group AS org_type,
       MAX(CASE WHEN ref_date = 2024 THEN value END) AS pct_2024,
       MAX(CASE WHEN ref_date = 2025 THEN value END) AS pct_2025,
       MAX(CASE WHEN ref_date = 2026 THEN value END) AS pct_2026,
       MAX(CASE WHEN ref_date = 2026 THEN status END) AS status_2026
FROM ai_use
WHERE geo = 'Canada'
  AND answer LIKE 'Yes%'
  AND business_group IN ('Private sector businesses', 'Non-profit organizations',
                         'Non-profit organizations serving businesses',
                         'Non-profit organizations serving households or individuals',
                         'Government agencies')
GROUP BY business_group
ORDER BY pct_2026 DESC NULLS LAST;