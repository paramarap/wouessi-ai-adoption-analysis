SELECT 
ref_date,
value,
status
FROM ai_use
WHERE geo = 'Canada'
  AND business_group = 'North American Industry Classification System (NAICS), all industries'
  AND answer LIKE 'Yes%'
ORDER BY ref_date;
