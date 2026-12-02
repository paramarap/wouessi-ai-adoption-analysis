# Project Log

## 2026-11-30 — CSV Profiling Script

### What I Built
- Created `src/profile_csv.py` to inspect raw CSV files read-only before writing cleaning rules.
- Added command-line argument validation (`sys.argv`), row/column counts, per-column null percentage and distinct value summaries, and a `STATUS` value breakdown (including blank cells).
- Tested the profiler on StatCan (`33101167.csv`, 18,760 rows) and CanadaBuys (`2025-2026-TenderNotice-AvisAppelOffres.csv`).

### What I Learned
- StatCan CSVs include a UTF-8 BOM (`\ufeff`), so `encoding="utf-8-sig"` is required to keep the first column name clean.
- Large mixed-type CSVs like CanadaBuys need `low_memory=False` so pandas scans the entire file before inferring column types.
- `df["col"].isna().mean()` computes the exact null fraction because Python treats `True` as `1` and `False` as `0`.
- `.value_counts()` drops missing values by default unless `.fillna("blank")` is called first.

### What's Next
- Review the profiling outputs for `VALUE` (~29% null in StatCan) and `gsin-nibs` (~96% null in CanadaBuys) to define cleaning and filtering rules.
- Document confirmed column types, meanings, and status codes in `docs/data_dictionary.md`.

## 2026-12-01 — Exercises with Pandas in Notebook

### What I Built
- Created some scripts in `notebooks/01_explore_statcan.ipynb` to analyze data in the 33101167.csv file from StatCan.
- Drafted the start of the data dictionary (found in `docs/data_dictionary.md`) using findings from profiling the csv files and some scripts in my notebook.
