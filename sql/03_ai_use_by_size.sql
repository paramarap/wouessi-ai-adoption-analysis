SELECT business_group,
       MAX(CASE WHEN ref_date = 2024 THEN value END) AS y2024,
       MAX(CASE WHEN ref_date = 2025 THEN value END) AS y2025,
       MAX(CASE WHEN ref_date = 2026 THEN value END) AS y2026
FROM ai_use
WHERE geo = 'Canada'
  AND answer LIKE 'Yes%'
  AND business_group IN ('1 to 4 employees', '5 to 19 employees',
                         '20 to 99 employees', '100 or more employees')
GROUP BY business_group
ORDER BY y2026;
