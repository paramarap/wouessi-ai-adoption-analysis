-- 29_top_digital_suppliers.sql
-- Purpose: suppliers winning the most federal digital work (awards, all departments).
-- Brief link: competitor benchmarking; seed list for competitor_tracker.csv.
-- Source: awards. Counts distinct contracts, not dollars (award values repeat across
-- suppliers on shared arrangements, so they must not be summed).

SELECT supplier_name,
       COUNT(DISTINCT contract_number) AS digital_awards,
       COUNT(DISTINCT contract_number) FILTER (WHERE is_services) AS digital_service_awards,
       COUNT(DISTINCT buyer) AS departments_served,
       ROUND(MEDIAN(value_cad)) AS median_value_cad,
       MODE(supplier_province) AS province
FROM awards
WHERE is_latest
  AND is_digital
  AND NOT is_amendment
GROUP BY supplier_name
ORDER BY digital_service_awards DESC, digital_awards DESC
LIMIT 25;
