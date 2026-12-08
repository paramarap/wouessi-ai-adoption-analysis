-- 20_comparator_industries_2021.sql
-- Purpose: digital maturity of Wouessi's comparator industries (computer systems design,
--          consulting, advertising, data hosting) vs the private sector, 2021.
-- Brief link: competitor/comparator benchmarking at industry level.
-- Source: digital_baseline. 2021 is the latest year with detailed NAICS codes.

SELECT answer AS technology,
       MAX(CASE WHEN industry = 'Private sector' THEN value END) AS private_sector,
       MAX(CASE WHEN naics_code = '5415' THEN value END) AS computer_systems_5415,
       MAX(CASE WHEN naics_code = '5416' THEN value END) AS consulting_5416,
       MAX(CASE WHEN naics_code = '5418' THEN value END) AS advertising_5418,
       MAX(CASE WHEN naics_code = '518'  THEN value END) AS data_hosting_518
FROM digital_baseline
WHERE ref_date = 2021
  AND enterprise_size = 'Total, all enterprises'
  AND answer IN ('Cloud computing', 'Customer relationship management (CRM) software',
                 'Big data analytics', 'Software and hardware using artificial intelligence (AI)',
                 'Open source software', 'Company apps')
GROUP BY answer
ORDER BY computer_systems_5415 DESC NULLS LAST;
