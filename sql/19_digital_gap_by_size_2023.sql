-- 19_digital_gap_by_size_2023.sql
-- Purpose: digital adoption gap between micro, small, medium and large firms (2023).
-- Brief link: SME barriers; how far small firms lag on the basics.
-- Source: digital_baseline. Micro-size enterprises are only in their own row.

SELECT answer AS technology,
       MAX(CASE WHEN enterprise_size = 'Micro-size enterprises'  THEN value END) AS micro,
       MAX(CASE WHEN enterprise_size = 'Small size enterprises'  THEN value END) AS small,
       MAX(CASE WHEN enterprise_size = 'Medium size enterprises' THEN value END) AS medium,
       MAX(CASE WHEN enterprise_size = 'Large size enterprises'  THEN value END) AS large,
       ROUND(MAX(CASE WHEN enterprise_size = 'Large size enterprises' THEN value END)
           - MAX(CASE WHEN enterprise_size = 'Small size enterprises' THEN value END), 1) AS large_minus_small
FROM digital_baseline
WHERE industry = 'Private sector'
  AND ref_date = 2023
  AND answer IN ('Cloud computing', 'Customer relationship management (CRM) software',
                 'Software and hardware using artificial intelligence (AI)',
                 'Company websites', 'Email marketing', 'No web presence',
                 'Business receives orders or makes sales of goods or services over the Internet')
GROUP BY answer
ORDER BY large_minus_small DESC;
