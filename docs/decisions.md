# Architecture & Data Decisions

## 2026-11-30 — Read-Only Profiling Before Cleaning
- **Decision:** Profile every raw file before cleaning, strictly read-only, with zero edits to files under `data/raw/`.
- **Why:** Inspecting row counts, null rates, distinct counts, and status codes upfront exposes missingness patterns and encoding quirks so cleaning rules are evidence-based and raw source data stays reproducible.