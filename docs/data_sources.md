# Data Sources

Provenance log for every dataset used in this project. Raw files live in `data/raw/`. Dates are when I downloaded them.

**Download date:** 2026-11-29
**Raw data rule:** raw files are never edited. All cleaning happens in `src/` and writes to `data/processed/`.

---

## 1. Statistics Canada (StatCan)

**Publisher:** Statistics Canada
**How downloaded:** table page, then Download options, then Download entire table (CSV). URL pattern: `https://www150.statcan.gc.ca/t1/tbl1/en/tv.action?pid=<table number without hyphens>`
**Location:** `data/raw/statcan/` (each data file has a matching `_MetaData.csv`)
**Licence:** Statistics Canada Open Licence

### 1a. Canadian Survey on Business Conditions (CSBC)

| Table | File | Topic | Survey period |
|---|---|---|---|
| 33-10-0825-01 | `33100825.csv` | AI use and application types | Q2 2024 |
| 33-10-1004-01 | `33101004.csv` | AI use and application types | Q2 2025 |
| 33-10-1167-01 | `33101167.csv` | AI use and application types | Q2 2026 |
| 33-10-0878-01 | `33100878.csv` | Planned AI use and planned types | Q3 2024 |
| 33-10-1045-01 | `33101045.csv` | Planned AI use and planned types | Q3 2025 |
| 33-10-0879-01 | `33100879.csv` | Reasons for not planning to use AI | Q3 2024 |
| 33-10-1046-01 | `33101046.csv` | Reasons for not planning to use AI | Q3 2025 |
| 33-10-1169-01 | `33101169.csv` | Barriers limiting AI use | Q2 2026 |
| 33-10-1168-01 | `33101168.csv` | Training and staffing changes due to AI | Q2 2026 |
| 33-10-0823-01 | `33100823.csv` | Challenges adopting technologies (with extent scale) | Q2 2024 |
| 33-10-0826-01 | `33100826.csv` | AI impact on tasks and employment | Q2 2024 |
| 33-10-0827-01 | `33100827.csv` | Changes made when using AI | Q2 2024 |
| 33-10-0997-01 | `33100997.csv` | Importance of digital infrastructure investments | Q2 2025 |

**Reference windows (from metadata notes):**
- Q2 2024: April 2023 to May 2024
- Q2 2026: April 2025 to May 2026
- Q3 2025 (planned use): July 2025 to August 2026

**Denominators:**
- Planned AI types: share of firms that plan to use AI (documented).
- Reasons for not planning: share of firms with no plans (documented).
- Used AI types: share of AI users (inferred, not documented).
- 2026 barriers: share of all respondents (inferred, not documented).

**Quality and symbols:** A to D quality grades, E use with caution, F too unreliable (suppressed), `..` not available, `x` suppressed. Cleaning rule: drop F, `..` and `x`, flag E.

### 1b. Survey of Digital Technology and Internet Use (SDTIU)

| Table | File | Topic | Years |
|---|---|---|---|
| 22-10-0117-01 | `22100117.csv` | ICT used by enterprises | 2019, 2021, 2023 |
| 22-10-0120-01 | `22100120.csv` | Types of web presence | 2019, 2021, 2023 |
| 22-10-0123-01 | `22100123.csv` | Online orders and sales | 2019, 2021, 2023 |

---

## 2. CanadaBuys (Public Services and Procurement Canada)

**Publisher:** Public Services and Procurement Canada, via the Open Government Portal
**Location:** `data/raw/canadabuys/` (gitignored because of file size)
**Licence:** Open Government Licence, Canada
**Coverage:** federal procurement only (no provincial, municipal or broader public sector)
**Fiscal years:** 2024-25, 2025-26, 2026-27 (2026-27 is a partial year and updates over time)

| Dataset | Files | Rows (all 3 years) | Dataset page |
|---|---|---|---|
| Tender notices | `*-TenderNotice-AvisAppelOffres_1.csv` | 18,293 | https://open.canada.ca/data/en/dataset/6abd20d4-7a1c-4b38-baa2-9525d0bb2fd2 |
| Award notices | `*-awardNotice-avisAttribution.csv` | 19,598 | https://open.canada.ca/data/en/dataset/a1acb126-9ce8-40a9-b889-5da2b1dd20cb |
| Contract history | `*-contractHistory-contratsOctroyes.csv` | 15,814 | https://open.canada.ca/data/en/dataset/4fe645a1-ffcd-40c1-9385-2c771be956a4 |

---

## 4. Not used but was considered

- Eurostat and OECD AI adoption tables (international benchmarks): Scope limited to Canadian data.
- Canadian Business Counts (firm-count denominators): not downloaded.