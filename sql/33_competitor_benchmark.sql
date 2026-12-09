-- 33_competitor_benchmark.sql
-- Purpose: who wins federal digital services work, grouped into competitor segments
--          (large consultancies, IT staffing firms, IT services firms, software vendors).
-- Brief link: competitor/comparator benchmarking. Where a small digital agency like
--             Wouessi would actually be competing.
-- Source: awards (all departments) joined to data/custom/competitor_segments.csv.
-- Supplier names are normalized first (lowercase, no punctuation, no Inc/Ltd/LLP) so that
-- "S.I. SYSTEMS LTD" and "S.i. Systems ULC" count as one firm.
-- Segments were assigned by the analyst from public company descriptions; "Unclassified"
-- means not checked yet. Counts are distinct contracts, not dollars.

WITH digital_service_awards AS (
    SELECT *,
           regexp_replace(trim(regexp_replace(regexp_replace(lower(supplier_name), '[^a-z0-9 ]', ' ', 'g'),
               '\b(inc|incorporated|ltd|limited|ulc|llp|corp|corporation|limitee|co|canada|the)\b', ' ', 'g')),
               '\s+', ' ', 'g') AS supplier_key
    FROM awards
    WHERE is_latest
      AND is_digital
      AND is_services
      AND NOT is_amendment
),
by_supplier AS (
    SELECT supplier_key,
           COUNT(DISTINCT contract_number) AS awards,
           COUNT(DISTINCT buyer) AS departments,
           MEDIAN(value_cad) AS median_value_cad
    FROM digital_service_awards
    GROUP BY supplier_key
)
SELECT COALESCE(s.segment, 'Long tail (not in top list)') AS segment,
       COUNT(*) AS suppliers,
       SUM(b.awards) AS awards,
       ROUND(100.0 * SUM(b.awards) / SUM(SUM(b.awards)) OVER (), 1) AS pct_of_awards,
       ROUND(MEDIAN(b.median_value_cad)) AS typical_award_cad
FROM by_supplier b
LEFT JOIN competitor_segments s USING (supplier_key)
GROUP BY ALL
ORDER BY awards DESC;
