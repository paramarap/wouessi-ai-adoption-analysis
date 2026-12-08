-- 25_digital_tender_types.sql
-- Purpose: how digital work is bought: notice type, procurement method and selection criteria.
-- Brief link: proposal/RFP generation. Which formats a proposal tool must support, and how
--             often bids are judged on technical merit (heavier writing) vs lowest price.
-- Source: tenders.

SELECT notice_type,
       procurement_method,
       selection_criteria,
       COUNT(*) AS opportunities
FROM tenders
WHERE is_latest
  AND is_digital
GROUP BY ALL
ORDER BY opportunities DESC
LIMIT 15;
