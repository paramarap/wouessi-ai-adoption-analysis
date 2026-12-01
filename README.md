# Wouessi AI Adoption Analysis

A consulting-style portfolio project revisiting a four-month WEAccelerate brief for Wouessi Inc. The analysis will assess practical AI and digital transformation opportunities for a digital-services SME, with attention to content automation, proposal/RFP workflows, CMS intelligence, low-infrastructure adoption, and public procurement.

## Scope

The project uses public Canadian business and procurement data to inform practical recommendations.

## Data and current status

- **Statistics Canada:** business surveys on AI use, barriers, technology adoption, ICT, web presence, and online orders.
- **CanadaBuys:** federal tender notices, award notices, and contract history for fiscal years 2024–25 through partial 2026–27.
- Original downloads belong in `data/raw/`. They are intentionally excluded from Git; see [`docs/data_sources.md`](docs/data_sources.md) for provenance and coverage.
- No cleaned or analysis-ready tables have been produced yet.

## Workflow

1. Put original downloads in `data/raw/<source>/` without editing them.
2. Profile and validate the files; record field definitions and quality rules in `docs/data_dictionary.md`.
3. Use Python/pandas for reproducible cleaning and write outputs to `data/processed/`.
4. Query local CSVs or processed tables with DuckDB SQL; no database server is required.
5. Build visualizations from the processed tables and write the Draft Report and Final Strategy Report in reports/.

Raw inputs are treated as immutable. Processed data and reports should be reproducible from the documented inputs and scripts.

## Getting started

Create and activate a virtual environment, then install the project dependencies:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
```

Profile one CSV without changing it:

```bash
python src/profile_csv.py data/raw/statcan/33100825.csv
```

The example path must exist on your machine. Raw data files are not tracked in Git, so each analyst must obtain them from the documented sources.

## Repository map

| Path | Purpose |
|---|---|
| `data/raw/` | Original, unmodified downloads; local only |
| `data/processed/` | Reproducible cleaned tables |
| `data/custom/` | Documented manually curated lookup tables |
| `docs/` | Source notes, data dictionary, and project learnings |
| `notebooks/` | Exploratory work; repeatable logic belongs in `src/` or `sql/` |
| `reports/` | Visualizations and recommendations |
| `src/` | Small, reusable Python scripts |
| `sql/` | DuckDB queries for exploration and aggregation |

## Interpretation notes

Statistics Canada tables are aggregate estimates, not business-level records. Keep their quality and suppression markers visible and compare survey periods only when the measures and populations align. CanadaBuys is federal procurement data; a tender or contract is not by itself evidence of a suitable opportunity for Wouessi.