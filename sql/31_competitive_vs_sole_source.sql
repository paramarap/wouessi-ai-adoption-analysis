-- 31_competitive_vs_sole_source.sql
-- Purpose: how PSPC digital services contracts were awarded (competitive vs non-competitive),
--          with typical values.
-- Brief link: how much digital work is open to a newcomer through a proposal.
-- Source: contracts.

SELECT COALESCE(procurement_method, 'Not stated') AS procurement_method,
       COUNT(*) AS contracts,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct,
       ROUND(MEDIAN(value_cad)) AS median_value_cad
FROM contracts
WHERE is_latest
  AND is_spend
  AND is_digital
  AND is_services
GROUP BY ALL
ORDER BY contracts DESC;
