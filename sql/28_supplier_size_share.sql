-- 28_supplier_size_share.sql
-- Purpose: share of PSPC contracts won by each supplier size, digital services vs all spend.
-- Brief link: SME competitiveness; how much digital federal work goes to firms like Wouessi.
-- Source: contracts. About a third of contracts have no supplier size (excluded here).

SELECT supplier_size,
       COUNT(*) FILTER (WHERE is_digital AND is_services) AS digital_services,
       ROUND(100.0 * COUNT(*) FILTER (WHERE is_digital AND is_services)
             / SUM(COUNT(*) FILTER (WHERE is_digital AND is_services)) OVER (), 1) AS digital_services_pct,
       COUNT(*) AS all_contracts,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS all_pct
FROM contracts
WHERE is_latest
  AND is_spend
  AND supplier_size IS NOT NULL
GROUP BY supplier_size
ORDER BY CASE supplier_size WHEN '1 to 4' THEN 1 WHEN '5 to 19' THEN 2
              WHEN '20 to 99' THEN 3 WHEN '100 to 499' THEN 4 ELSE 5 END;
