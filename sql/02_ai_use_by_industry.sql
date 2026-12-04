SELECT business_group, value, status
FROM ai_use
WHERE geo = 'Canada'
  AND ref_date = 2026
  AND answer LIKE 'Yes%'
  AND business_group LIKE '%[%]%'
ORDER BY value DESC;
