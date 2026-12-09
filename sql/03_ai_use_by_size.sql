-- 03_ai_use_by_size.sql
-- Purpose: AI adoption by employee size, 2024 to 2026.
-- Brief link: SME adoption. Shows whether small firms are falling behind.
-- Source: ai_use.

SELECT business_group AS employee_size,
       MAX(CASE WHEN ref_date = 2024 THEN value END) AS pct_2024,
       MAX(CASE WHEN ref_date = 2025 THEN value END) AS pct_2025,
       MAX(CASE WHEN ref_date = 2026 THEN value END) AS pct_2026,
       MAX(CASE WHEN ref_date = 2026 THEN status END) AS status_2026
FROM ai_use
WHERE geo = 'Canada'
  AND answer LIKE 'Yes%'
  AND business_group IN ('1 to 4 employees', '5 to 19 employees',
                         '20 to 99 employees', '100 or more employees')
GROUP BY business_group
ORDER BY pct_2026;
