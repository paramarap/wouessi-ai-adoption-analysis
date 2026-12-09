# Wouessi AI Adoption Analysis

A consulting-style portfolio project that revisits a four-month WEAccelerate brief for Wouessi Inc., a Toronto digital services SME (custom software, web and CMS platforms, AI and data tools). The question: where should a small digital agency focus its AI offer, and is AI-assisted proposal writing worth it for chasing public-sector work?

**Write-up:** Coming soon...

The analysis uses only public data: 16 Statistics Canada tables on business AI and technology use, and three CanadaBuys datasets on federal tenders, awards and contracts (FY2024-25 to part of FY2026-27).

## Key findings

| # | Finding | Query |
|---|---|---|
| 1 | AI use among Canadian businesses tripled in two surveys: 6.1% (Q2 2024) to 19.2% (Q2 2026). | 01 |
| 2 | Small firms are falling behind. In 2024 every size group sat near 6%. By 2026 firms with 100+ employees reached 27.8%, firms with 5 to 19 employees only 14.9%. | 03 |
| 3 | AI users mostly use it for data analytics (36.6%), text analytics (34.5%) and chatbots (28.2%). Planned chatbot use nearly doubled (18.7% to 34.8% of planners). | 07, 11 |
| 4 | Among firms not planning to use AI, 78% say it is "not relevant" and 11% lack knowledge of what it can do. Cost is a minor reason (4.7%). | 12 |
| 5 | Firms that use AI and have 20 to 99 employees are the most likely to hire outside consultants or vendors (20.7%, vs 8.7% at 5 to 19 employees). | 15 |
| 6 | About 450 federal digital opportunities a year, a median of 28 days to respond, and most digital RFPs are scored on technical merit plus price. | 21, 24, 25 |
| 7 | Firms with 500+ employees win 45% of PSPC digital services contracts, almost double their 25% share of all contracts. | 28 |
| 8 | AI-assisted proposal writing is worth roughly $105K a year in the base case, but loses money (about -$3K) if the workflow does not change. | 32 |
| 9 | Top priorities for Wouessi: small-business websites with AI content features, proposal drafting, AI data dashboards and AI readiness training. | 34 |

Charts are in `reports/figures/`.

## How to reproduce

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
```

1. Download the raw files listed in [`docs/data_sources.md`](docs/data_sources.md) into `data/raw/statcan/` and `data/raw/canadabuys/` (raw files are not in Git).
2. Clean:
   ```bash
   python src/clean_statcan.py
   python src/clean_sdtiu.py
   python src/clean_tenders.py
   python src/clean_contracts.py
   ```
3. Query: `python src/run_sql.py sql/01_ai_use_trend.sql` (any file in `sql/`).
4. Charts: `python src/make_charts.py`

## Repository map

| Path | Purpose |
|---|---|
| `data/raw/` | Original downloads, never edited, local only |
| `data/processed/` | Cleaned tables produced by `src/` (13 tables) |
| `data/custom/` | Hand-built tables: label map, competitor segments, use-case scores |
| `src/` | Cleaning scripts, SQL runner, chart builder |
| `sql/` | 34 DuckDB queries, one question each, with a comment header |
| `notebooks/` | Exploration and checks |
| `reports/figures/` | Charts used in the write-up |
| `docs/` | Data sources, data dictionary, SQL query guide |

## Method notes and limits

- Statistics Canada tables are survey estimates (percentages, not counts). Quality grades are kept, and grade D or worse is not quoted.
- CanadaBuys covers federal procurement only. Contract history covers PSPC contracts only. A third of contracts have no supplier size.
- "Digital" is a flag built from UNSPSC codes and title keywords, checked by hand on a sample.
- The savings model (query 32) is a scenario model. Every input is either computed from the cleaned data or taken from a cited public source, listed in `docs/data_sources.md`. None of it is Wouessi's own data.
- Use-case scores (query 34) are analyst judgments; the evidence column links each score to the queries behind it.

## Stack

Python (pandas) for cleaning, DuckDB SQL for analysis, matplotlib for charts.
