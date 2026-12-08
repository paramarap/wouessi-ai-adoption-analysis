-- 30_tender_to_award_link.sql
-- Purpose: for digital tenders, how many led to a published award, and how many suppliers
--          won each one.
-- Brief link: proposal win economics; a rough sense of how competitive digital bids are.
-- Source: tenders joined to awards on solicitation_number (about 55% of awards link).
-- An unmatched tender is not proof of no award (it may be published later or elsewhere).

WITH digital_tenders AS (
    SELECT solicitation_number, fiscal_year
    FROM tenders
    WHERE is_latest
      AND is_digital
      AND status = 'Expired'
      AND solicitation_number IS NOT NULL
),
winners AS (
    SELECT solicitation_number,
           COUNT(DISTINCT supplier_name) AS n_suppliers
    FROM awards
    WHERE NOT is_amendment
    GROUP BY solicitation_number
)
SELECT t.fiscal_year,
       COUNT(*) AS expired_digital_tenders,
       COUNT(w.solicitation_number) AS with_award,
       ROUND(100.0 * COUNT(w.solicitation_number) / COUNT(*), 1) AS award_found_pct,
       ROUND(AVG(w.n_suppliers), 1) AS avg_suppliers_per_award
FROM digital_tenders t
LEFT JOIN winners w USING (solicitation_number)
GROUP BY t.fiscal_year
ORDER BY t.fiscal_year;
