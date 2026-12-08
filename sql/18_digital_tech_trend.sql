-- 18_digital_tech_trend.sql
-- Purpose: private-sector use of key digital technologies, 2019 / 2021 / 2023.
-- Brief link: digital maturity baseline before AI (cloud, CRM and websites are the
--             foundation that low-infrastructure AI builds on).
-- Source: digital_baseline (SDTIU). Excludes micro firms (0 to 4 employees).

SELECT answer AS technology,
       MAX(CASE WHEN ref_date = 2019 THEN value END) AS pct_2019,
       MAX(CASE WHEN ref_date = 2021 THEN value END) AS pct_2021,
       MAX(CASE WHEN ref_date = 2023 THEN value END) AS pct_2023
FROM digital_baseline
WHERE industry = 'Private sector'
  AND enterprise_size = 'Total, all enterprises'
  AND answer IN ('Cloud computing', 'Customer relationship management (CRM) software',
                 'Enterprise resource planning (ERP) software', 'Big data analytics',
                 'Software and hardware using artificial intelligence (AI)',
                 'Open source software', 'Company websites', 'Social media accounts')
GROUP BY answer
ORDER BY pct_2023 DESC NULLS LAST;
