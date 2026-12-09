-- 27_digital_contract_values.sql
-- Purpose: typical value of PSPC contracts: digital services vs digital goods vs everything.
-- Brief link: profit model input (average contract value), competitor benchmarking.
-- Source: contracts (PSPC only). One row per contract (is_latest), real spend only (is_spend).
-- Used medians and percentiles: a few contracts are worth billions.

SELECT CASE WHEN is_digital AND is_services THEN '1. Digital services'
            WHEN is_digital THEN '2. Digital goods (licences, software)'
            ELSE '3. Non-digital' END AS segment,
       COUNT(*) AS contracts,
       ROUND(quantile_cont(value_cad, 0.25)) AS p25,
       ROUND(MEDIAN(value_cad)) AS median,
       ROUND(quantile_cont(value_cad, 0.75)) AS p75,
       ROUND(quantile_cont(value_cad, 0.90)) AS p90
FROM contracts
WHERE is_latest
  AND is_spend
GROUP BY segment
ORDER BY segment;
