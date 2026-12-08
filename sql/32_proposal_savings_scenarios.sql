-- 32_proposal_savings_scenarios.sql
-- Purpose: scenario model of what AI-assisted proposal writing could save and earn for a
--          firm like Wouessi. Low / base / high cases.
-- Brief link: cost savings and profit estimate for the Final Strategy Report.
-- DATA inputs come from the cleaned tables. ASSUMPTIONS are placeholders: replace them with
-- sourced figures or clearly label them in the report. Nothing here is Wouessi's real data.

WITH data_inputs AS (
    SELECT
        -- digital services opportunities per full fiscal year (2025-2026)
        (SELECT COUNT(*) FROM tenders
          WHERE is_latest AND is_digital AND is_services
            AND fiscal_year = '2025-2026') AS market_bids_per_year,
        -- median PSPC digital services contract value
        (SELECT MEDIAN(value_cad) FROM contracts
          WHERE is_latest AND is_spend AND is_digital AND is_services) AS median_contract_cad
),
assumptions AS (
    SELECT * FROM (VALUES
        -- scenario, share of market bid on, hours per proposal, loaded hourly cost,
        -- % of proposal time saved, win rate, profit margin, annual tool cost
        ('low',  0.03, 40.0, 60.0, 0.20, 0.10, 0.10, 3000.0),
        ('base', 0.05, 60.0, 75.0, 0.30, 0.15, 0.15, 3000.0),
        ('high', 0.08, 80.0, 90.0, 0.40, 0.20, 0.20, 3000.0)
    ) AS a(scenario, bid_share, hours_per_bid, hourly_cost, time_saved, win_rate, margin, tool_cost)
),
model AS (
    SELECT a.*,
           d.market_bids_per_year,
           d.median_contract_cad,
           ROUND(d.market_bids_per_year * a.bid_share) AS bids_per_year,
           ROUND(d.market_bids_per_year * a.bid_share) * a.hours_per_bid * a.time_saved AS hours_saved
    FROM assumptions a
    CROSS JOIN data_inputs d
)
SELECT scenario,
       market_bids_per_year,
       bids_per_year,
       ROUND(hours_saved) AS hours_saved,
       ROUND(hours_saved * hourly_cost - tool_cost) AS net_cost_savings_cad,
       ROUND(hours_saved / hours_per_bid, 1) AS extra_bids_possible,
       ROUND(hours_saved / hours_per_bid * win_rate * median_contract_cad * margin) AS extra_profit_cad
FROM model
ORDER BY CASE scenario WHEN 'low' THEN 1 WHEN 'base' THEN 2 ELSE 3 END;
