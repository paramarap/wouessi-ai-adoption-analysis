-- 10_ai_plans_by_size.sql
-- Purpose: share of businesses PLANNING to use AI in the next 12 months, by size, 2024 vs 2025.
-- Brief link: SME adoption pipeline. Future demand for adoption help.
-- Source: ai_plans (Q3 surveys). Value = % of all businesses.

SELECT business_group AS employee_size,
       MAX(CASE WHEN ref_date = 2024 THEN value END) AS pct_plan_2024,
       MAX(CASE WHEN ref_date = 2025 THEN value END) AS pct_plan_2025,
       MAX(CASE WHEN ref_date = 2025 THEN status END) AS status_2025
FROM ai_plans
WHERE geo = 'Canada'
  AND answer LIKE 'Yes%'
  AND business_group IN ('Business or organization size of employment, all employment sizes',
                         '1 to 4 employees', '5 to 19 employees',
                         '20 to 99 employees', '100 or more employees')
GROUP BY business_group
ORDER BY pct_plan_2025;