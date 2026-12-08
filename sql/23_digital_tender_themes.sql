-- 23_digital_tender_themes.sql
-- Purpose: classify digital opportunities into themes that match Wouessi's services
--          (web/CMS, AI, data/analytics, software/IT) using the title.
-- Brief link: use-case prioritization; which service lines have the most public demand.
-- Source: tenders. First matching theme wins (order of WHEN clauses matters).

SELECT CASE
           WHEN regexp_matches(lower(title), '\b(website|web site|web portal|web development|content management|cms|drupal|wordpress)\b') THEN 'Web and CMS'
           WHEN regexp_matches(lower(title), '\b(ai|artificial intelligence|machine learning|generative|chatbots?)\b') THEN 'AI'
           WHEN regexp_matches(lower(title), '\b(data|analytics|dashboards?|business intelligence|power bi)\b') THEN 'Data and analytics'
           WHEN regexp_matches(lower(title), '\b(licen[cs]es?|subscriptions?|renewal|maintenance)\b') THEN 'Software licences and support'
           ELSE 'Other software and IT services'
       END AS theme,
       COUNT(*) AS opportunities,
       SUM(is_services::INT) AS services,
       MEDIAN(response_days) AS median_response_days
FROM tenders
WHERE is_latest
  AND is_digital
GROUP BY theme
ORDER BY opportunities DESC;
