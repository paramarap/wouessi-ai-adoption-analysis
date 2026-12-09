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
| Tender notices | `*-TenderNotice-AvisAppelOffres.csv` | 18,293 | https://open.canada.ca/data/en/dataset/6abd20d4-7a1c-4b38-baa2-9525d0bb2fd2 |
| Award notices | `*-awardNotice-avisAttribution.csv` | 19,598 | https://open.canada.ca/data/en/dataset/a1acb126-9ce8-40a9-b889-5da2b1dd20cb |
| Contract history | `*-contractHistory-contratsOctroyes.csv` | 15,814 | https://open.canada.ca/data/en/dataset/4fe645a1-ffcd-40c1-9385-2c771be956a4 |

---

## 3. Not used but was considered

- Eurostat and OECD AI adoption tables (international benchmarks): Scope limited to Canadian data.
- Canadian Business Counts (firm-count denominators): not downloaded.

---

## Sources for the savings model assumptions (query 32)

Checked 2026-12-09. These are published figures used as model inputs, not downloaded datasets.

| Input | Conservative | Base | Optimistic | Source |
|---|---|---|---|---|
| Hours per proposal | 27 | 33 | 87.4 | Loopio, *2026 RFP Response Trends & Benchmarks* (SMB 27, average 33); AutogenAI proposal-writer survey (87.4, vendor survey) |
| Hourly cost (CAD) | 34.62 | 45.67 | 72.12 | Job Bank, Toronto Region wages: technical writer median; information systems analyst median and high. Wages only, no benefits |
| Share of proposal time saved by AI | 6% | 25% | 40% | Loopio 2026 (35 to 33 hours per RFP while 79% of teams used AI); Dell'Acqua et al. 2023, HBS Working Paper 24-013 (25.1% faster); Noy and Zhang 2023, *Science* (40% less time) |
| Win rate | 15.5% | 31% | 39% | Loopio 2026 average win rate (39%); 3.2 bids per competed contract, US GAO data as reported by FedScanner, so 1 in 3.2 is about 31%; conservative is half that (assumption) |
| Operating profit margin | 6.0% | 6.8% | 9.4% | Statistics Canada, *Software development and computer services* (computer systems design and related services, 2023, 2024 and 2021) |
| AI tool cost (CAD per year) | 5,040 | 1,260 | 672 | OpenAI ChatGPT Business pricing (USD 20 per seat per month annual, 25 monthly, Premium 100), converted at 1.40 CAD per USD |
| Bids per year | 9 | 26 | 52 | Computed: 103 open digital services RFPs in FY2025-26, 9 matching Wouessi themes; base and optimistic bid on 25% and 50% |
| Contract value per year (CAD) | 259,685 | 706,640 | 706,640 | Computed: PSPC digital services contracts won through open bidding (73), value divided by contract years, p25 and median |

Context: the Office of the Procurement Ombud found only one bid in 29% of open competitive federal processes reviewed (2018 to 2023), so competition for federal work is often thin.

