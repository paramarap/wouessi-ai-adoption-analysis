-- 32_proposal_savings_scenarios.sql
-- Purpose: scenario model of what AI-assisted proposal writing could save and earn for a
--          small digital services firm like Wouessi bidding on federal digital work.
-- Brief link: cost savings and profit estimate (proposal/RFP generation use case).
--
-- How to read it: three scenarios built from ranges, not one "true" answer.
--   conservative = every input at its least favourable sourced value
--   base         = central sourced value
--   optimistic   = every input at its most favourable sourced value
-- Nothing here is Wouessi's own data. Every number is either computed from the cleaned
-- tables (data_inputs) or taken from a cited public source (assumptions). Sources are listed
-- at the bottom of this file and in docs/decisions.md.

WITH open_digital_rfps AS (
    -- Federal digital services RFPs in the last full fiscal year that any firm can bid on
    -- (open or traditional competition, not restricted to supply arrangement holders).
    SELECT *,
           regexp_matches(lower(title),
               '\b(website|web site|web portal|web development|content management|cms|drupal|wordpress'
               || '|ai|artificial intelligence|machine learning|generative|chatbots?'
               || '|data|analytics|dashboards?|business intelligence|power bi)\b') AS fits_wouessi_theme
    FROM tenders
    WHERE is_latest
      AND is_digital
      AND is_services
      AND fiscal_year = '2025-2026'
      AND notice_type = 'Request for Proposal'
      AND procurement_method IN ('Competitive - Open bidding', 'Competitive - Traditional')
),
open_digital_contracts AS (
    -- PSPC digital services contracts won through open competition, with value per year
    SELECT value_cad / GREATEST(date_diff('day', start_date, end_date) / 365.25, 1) AS value_per_year
    FROM contracts
    WHERE is_latest
      AND is_spend
      AND is_digital
      AND is_services
      AND procurement_method = 'Competitive - Open bidding'
),
data_inputs AS (
    SELECT
        (SELECT COUNT(*) FROM open_digital_rfps) AS open_rfps,                                    -- 103
        (SELECT COUNT(*) FROM open_digital_rfps WHERE fits_wouessi_theme) AS themed_rfps,         -- 9
        (SELECT quantile_cont(value_per_year, 0.25) FROM open_digital_contracts) AS p25_value_per_year,
        (SELECT MEDIAN(value_per_year) FROM open_digital_contracts) AS median_value_per_year
),
assumptions AS (
    SELECT * FROM (VALUES
        -- scenario, sort, bid_share, hours_per_bid, hourly_cost_cad, time_saved,
        -- win_rate, margin, tool_cost_cad
        ('conservative', 1, NULL, 27.0, 34.62, 0.06, 0.155, 0.060, 5040.0),
        ('base',         2, 0.25, 33.0, 45.67, 0.25, 0.310, 0.068, 1260.0),
        ('optimistic',   3, 0.50, 87.4, 72.12, 0.40, 0.390, 0.094,  672.0)
    ) AS a(scenario, sort_order, bid_share, hours_per_bid, hourly_cost_cad, time_saved,
           win_rate, margin, tool_cost_cad)
),
model AS (
    SELECT a.*,
           d.*,
           -- conservative bids only on RFPs that match Wouessi's themes; others take a share
           CASE WHEN a.bid_share IS NULL THEN d.themed_rfps
                ELSE ROUND(d.open_rfps * a.bid_share) END AS bids_per_year,
           CASE WHEN a.scenario = 'conservative' THEN d.p25_value_per_year
                ELSE d.median_value_per_year END AS contract_value_per_year
    FROM assumptions a
    CROSS JOIN data_inputs d
),
results AS (
    SELECT *,
           bids_per_year * hours_per_bid * time_saved AS hours_saved
    FROM model
)
SELECT scenario,
       bids_per_year,
       ROUND(hours_saved) AS hours_saved,
       ROUND(hours_saved * hourly_cost_cad) AS labour_value_saved_cad,
       ROUND(hours_saved * hourly_cost_cad - tool_cost_cad) AS net_cost_savings_cad,
       ROUND(hours_saved / hours_per_bid, 1) AS extra_bids_possible,
       ROUND(hours_saved / hours_per_bid * win_rate, 2) AS expected_extra_wins,
       ROUND(hours_saved / hours_per_bid * win_rate * contract_value_per_year) AS extra_revenue_per_year_cad,
       ROUND(hours_saved / hours_per_bid * win_rate * contract_value_per_year * margin) AS extra_profit_per_year_cad
FROM results
ORDER BY sort_order;

/*
ASSUMPTION SOURCES (checked 2026-12-09)
  bids_per_year: data. 103 open digital services RFPs in FY2025-26; 9 match Wouessi themes
    (web/CMS, AI, data). Base and optimistic bid on 25% / 50% of the 103 (capacity choice:
    50% x 87 hours is about one full-time person).
 hours_per_bid: Loopio 2026 RFP Trends & Benchmarks: 27 hours for SMBs, 33 average.
    High: AutogenAI survey, 87.4 hours per response (vendor survey, likely skewed to large bids).
 hourly_cost_cad: Job Bank, Toronto Region wages. Technical writer median $34.62;
   information systems analyst median $45.67 and high $72.12. Wages only, no benefits or
   overhead, so savings are understated.
 time_saved: conservative 6% = Loopio 2026 observed drop from 35 to 33 hours per RFP with
   79% of teams using AI. Base 25% = Dell'Acqua et al. 2023 (BCG field experiment, 25.1%
   faster). Optimistic 40% = Noy and Zhang 2023, Science (40% less time on writing tasks).
 win_rate: optimistic 39% = Loopio 2026 average (established teams, all RFP types).
   Base 31% = fair share when a competed contract draws 3.2 bids on average (US GAO data,
   reported by FedScanner; no Canadian average published). Conservative 15.5% = half the
   fair share, a newcomer discount (assumption).
  margin: Statistics Canada operating profit margin, computer systems design and related
  services: 6.0% (2023), 6.8% (2024), 9.4% (2021).
  tool_cost_cad: ChatGPT Business, USD 20/seat/month annual or 25 monthly, Premium USD 100.
    Optimistic 2 standard seats annual, base 3 standard seats monthly, conservative 3
    premium seats. Converted at 1.40 CAD per USD (Bank of Canada, November 2026 range).
    contract_value_per_year: data. PSPC digital services contracts won through open bidding
    (73 contracts), value divided by contract years. Median $706,640; p25 $259,685.
*/