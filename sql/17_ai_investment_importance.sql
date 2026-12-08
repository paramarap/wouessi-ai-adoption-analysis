-- 17_ai_investment_importance.sql
-- Purpose: how important businesses rate investing in AI tools (2025), by size.
-- Brief link: appetite for low-cost AI adoption among SMEs.
-- Source: digital_investment_2025.

SELECT business_group AS employee_size,
       MAX(CASE WHEN level = 'very important'     THEN value END) AS very_important,
       MAX(CASE WHEN level = 'somewhat important' THEN value END) AS somewhat_important,
       MAX(CASE WHEN level = 'not important'      THEN value END) AS not_important,
       MAX(CASE WHEN level = 'not relevant'       THEN value END) AS not_relevant
FROM digital_investment_2025
WHERE geo = 'Canada'
  AND answer = 'Investment by this business or organization in artificial intelligence tools'
  AND business_group IN ('Business or organization size of employment, all employment sizes',
                         '1 to 4 employees', '5 to 19 employees',
                         '20 to 99 employees', '100 or more employees')
GROUP BY business_group
ORDER BY not_relevant DESC;
