-- 15_consultant_demand.sql
-- Purpose: share of AI-using businesses that turned to outside consultants or vendors,
--          by size (2024 and 2026), next to training and hiring.
-- Brief link: direct demand signal for a firm like Wouessi.
-- Source: ai_changes_2024, ai_changes_2026.

SELECT 2024 AS survey_year,
       business_group,
       answer AS change_made,
       value,
       status
FROM ai_changes_2024
WHERE geo = 'Canada'
  AND answer IN ('Used in vendors or consulting services to install or integrate AI',
                 'Trained current staff to use AI', 'Hired staff trained in AI')
  AND business_group IN ('Business or organization size of employment, all employment sizes',
                         '1 to 4 employees', '5 to 19 employees',
                         '20 to 99 employees', '100 or more employees')

UNION ALL

SELECT 2026, business_group, answer, value, status
FROM ai_changes_2026
WHERE geo = 'Canada'
  AND answer IN ('Use external consultants or vendors',
                 'Train existing employees', 'Hire employees with AI-related skills')
  AND business_group IN ('Business or organization size of employment, all employment sizes',
                         '1 to 4 employees', '5 to 19 employees',
                         '20 to 99 employees', '100 or more employees')
ORDER BY survey_year, change_made, business_group;
