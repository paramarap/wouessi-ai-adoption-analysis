-- temporary sql file for testing queries

SELECT fiscal_year,
       COUNT(*) AS opportunities,
       SUM(is_digital::INT) AS digital,
       SUM((is_digital AND is_services)::INT) AS digital_services,
       MEDIAN(response_days) FILTER (WHERE is_digital) AS median_days_digital
FROM tenders
WHERE is_latest
GROUP BY fiscal_year
ORDER BY fiscal_year;