-- 34_use_case_priority.sql
-- Purpose: rank AI use cases for Wouessi by a transparent priority score.
-- Brief link: use-case prioritization for the strategy recommendations.
-- Source: data/custom/ai_use_case_scores.csv. Scores (1 to 5) are analyst judgments; the
-- evidence column names the queries behind each demand score.
-- Formula: priority = 2 x demand + fit - effort - risk
--   demand counts double because the brief asks where clients are already moving;
--   effort and risk are subtracted because the brief asks for low-infrastructure adoption.
-- Change the weights below and rerun to see how sensitive the ranking is.

SELECT use_case_id,
       use_case,
       category,
       demand_score,
       fit_score,
       effort_score,
       risk_score,
       2 * demand_score + fit_score - effort_score - risk_score AS priority_score,
       RANK() OVER (ORDER BY 2 * demand_score + fit_score - effort_score - risk_score DESC) AS priority_rank,
       evidence
FROM ai_use_case_scores
ORDER BY priority_rank, use_case_id;
