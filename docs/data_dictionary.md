# Data Dictionary

What each dataset contains, how it is structured, and where it can mislead. Provenance (URLs, download dates, licences) is in `data_sources.md`. Cleaning choices and their reasons are in `decisions.md`.

**Status:** all 16 StatCan files and the 3 tender files are cleaned. Awards and contract history (6 files) are profiled but not yet cleaned.
**Labels:** *Confirmed* = seen in the files or metadata. *Inferred* = reasoned from the values, not stated by the publisher. *To verify* = not yet checked.

---

## 1. How the datasets fit together

| Layer | Datasets | Question |
|---|---|---|
| AI adoption and barriers | 13 CSBC tables | Who adopts AI, which types, what holds firms back |
| Digital maturity | 3 SDTIU tables | Cloud, CRM, web presence by industry and size |
| Public demand | CanadaBuys tender notices | How many digital and AI related opportunities exist |
| Winners and contract size | CanadaBuys awards and contract history | Who wins work, typical contract values |
| Wouessi side | `data/custom/` tables (to be built) | Competitors, use-case scoring |

**Hard limits**
- StatCan tables hold percentages only, never counts of firms.
- Tender notices hold no dollar values.
- CanadaBuys covers federal procurement only, and contract history covers PSPC contracts only.
- No data about Wouessi's own revenue or costs, so savings and profit figures need labeled assumptions.

---

## 2. Processed tables (`data/processed/`)

Built by `src/clean_statcan.py`, `src/clean_sdtiu.py` and `src/clean_tenders.py`. Never edited by hand.

### 2.1 CSBC tables (one shared schema)

Columns: `table_id`, `ref_date`, `geo`, `business_group`, `answer`, `level`, `value`, `status`.
- `level` holds a scale (extent, importance, impact) and is empty for tables without one.
- Rows with an empty `value` are dropped. `status` is kept so grade E can be flagged.

| Processed table | Source tables | Rows | Answers | Levels | Years |
|---|---|---|---|---|---|
| `ai_use` | 0825, 1004, 1167 | 38,873 | 20 | 0 | 2024, 2025, 2026 |
| `ai_reasons` | 0879, 1046 | 17,980 | 11 | 0 | 2024, 2025 |
| `ai_plans` | 0878, 1045 | 28,218 | 21 | 0 | 2024, 2025 |
| `ai_barriers_2026` | 1169 | 7,388 | 9 | 0 | 2026 |
| `ai_changes_2026` | 1168 | 3,048 | 5 | 0 | 2026 |
| `ai_changes_2024` | 0827 | 5,061 | 9 | 0 | 2024 |
| `tech_challenges_2024` | 0823 | 43,043 | 10 | 6 | 2024 |
| `digital_investment_2025` | 0997 | 15,636 | 4 | 5 | 2025 |
| `ai_impact_2024` | 0826 | 4,082 | 2 | 7 | 2024 |

All have 67 business groups, except `ai_changes_2026` with 66 (one group not published in that table).

### 2.2 `digital_baseline` (SDTIU)

Columns: `table_id`, `ref_date`, `industry`, `naics_code`, `enterprise_size`, `answer`, `value`, `status`.
- 10,442 rows (22100117: 6,527, 22100120: 3,101, 22100123: 814).
- Industries per year: 101 in 2019 and 2021, 19 in 2023.
- `naics_code` is empty for "Private sector" (the all-industries total).
- Discontinued series (`TERMINATED = t`) removed.

### 2.3 `tenders.parquet`

18,293 rows (one per notice), 26 columns. Saved as Parquet (about 11 MB vs 37 MB as CSV).

| Column | Meaning |
|---|---|
| `reference_number` | Unique per notice |
| `solicitation_number` | Groups notices for the same opportunity. Not unique (see `is_latest`). 2 are empty. |
| `amendment_number` | Amendment count for the notice |
| `title`, `description` | HTML decoded, tags removed, whitespace collapsed to one line |
| `publication_date`, `closing_date`, `expected_start_date`, `expected_end_date` | Real dates |
| `response_days` | Closing minus publication, in days. Empty if outside 0 to 365 (48 rows). |
| `status` | Expired or Cancelled |
| `notice_type`, `procurement_method`, `selection_criteria` | As published |
| `procurement_category` | `;`-separated: SRV services, GD goods, CNST construction, SRVTGD services tied to goods |
| `unspsc`, `unspsc_description` | `;`-separated codes and descriptions |
| `regions_of_delivery` | `;`-separated |
| `buyer` | Contracting department |
| `buyer_province` | Standardized. 58 rows are "Other or unknown". |
| `fiscal_year` | 2024-2025, 2025-2026, 2026-2027 (partial) |
| `is_services` | Category includes SRV |
| `digital_by_code` | UNSPSC starts with 4323 (software), 8111 (computer services) or 8116 (IT service delivery). 1,180 rows. |
| `digital_by_keyword` | Title matches a digital keyword list. 116 rows. |
| `is_digital` | Either of the two above. 1,242 rows. |
| `is_latest` | Last notice per solicitation. 16,896 rows. Use `WHERE is_latest` to count distinct opportunities. |

Latest-notice counts by fiscal year: 6,093, 6,613, 4,190. Digital: 411, 455, 280.

---

## 3. Statistics Canada: CSBC raw tables (13 files)

### 3.1 Shared structure
- **Grain:** one row per geography, business group, answer and year (and level in `33100823`, `33100997`).
- **Columns:** `REF_DATE`, `GEO`, `DGUID`, `Business characteristics`, one or two question columns, `UOM`, `UOM_ID`, `SCALAR_FACTOR`, `SCALAR_ID`, `VECTOR`, `COORDINATE`, `VALUE`, `STATUS`, `SYMBOL`, `TERMINATED`, `DECIMALS`.
- **Unit:** percent of a base that differs by table (see 3.4).
- **Geography:** 14 values (Canada plus provinces and territories). Ontario included.
- **Row check:** `33101167` has 18,760 rows = 14 geographies x 67 groups x 20 answers.
- **Missing values:** `VALUE` empty in roughly 12% to 40% of rows (about 29% in `33101167`). Every F and `..` row already has an empty `VALUE`. No `x` seen in `33101167`.
- **Quality grades (`STATUS`):** A to D quality, E use with caution, F too unreliable, `..` not available, `x` suppressed.

### 3.2 The 67 "Business characteristics" members
One column mixes 8 dimensions. Each starts with a total row.

| Dimension | Members | In scope |
|---|---|---|
| Industry (NAICS) | total + 16 sectors | Yes (focus on 51, 54, 56 plus the total) |
| Employee size | total + 4 (1 to 4, 5 to 19, 20 to 99, 100+) | Yes |
| Organization type | total + 5 | Yes |
| Business age | total + 4 | Yes |
| Urban/rural | total + 2 | Yes |
| Majority ownership | total + 6 | No |
| Visible minority ownership | total + 12 | No |
| International activity | total + 10 | No |

Industry rows are the only ones with a bracketed code (`[54]`), so `LIKE '%[%]%'` isolates them in SQL. The metadata's `Parent Member ID` gives the full structure if a `dim_map.csv` is needed later.

### 3.3 Tables

| File | Period | Content |
|---|---|---|
| `33100825` | Q2 2024 | AI use (Yes/No) plus 18 application types |
| `33101004` | Q2 2025 | Same |
| `33101167` | Q2 2026 | Same |
| `33100878` | Q3 2024 | Planned AI use plus planned types |
| `33101045` | Q3 2025 | Same (reworded) |
| `33100879` | Q3 2024 | Reasons for not planning to use AI (11 answers) |
| `33101046` | Q3 2025 | Same (reworded) |
| `33101169` | Q2 2026 | Barriers limiting AI use (9 answers) |
| `33101168` | Q2 2026 | Training and staffing changes due to AI (5 answers) |
| `33100823` | Q2 2024 | 10 adoption challenges x 6 extent levels |
| `33100826` | Q2 2024 | Two questions in one column: extent AI reduced tasks (4 levels), impact on employment (3 levels) |
| `33100827` | Q2 2024 | 9 changes made when using AI |
| `33100997` | Q2 2025 | 4 digital investment types x 5 importance levels |

**The 18 AI application types:** machine learning, natural language processing, virtual agents or chat bots, speech or voice recognition, recommendation systems, large language models, text analytics, data analytics, neural network, augmented reality, decision making systems, deep learning, image or pattern recognition, machine or computer vision, robotic process automation, biometrics, marketing automation, other type.

### 3.4 Denominators (who the percentage is of)

| Table group | Base | Status |
|---|---|---|
| Yes / No for AI use | All businesses | Confirmed (Yes + No = 100) |
| Application types used | Businesses that used AI | Inferred. Canada, sector 54, 2026: data analytics 48.6 while AI use is 32.4, so types cannot be shares of all firms. |
| Planned types | Businesses that plan to use AI | Confirmed (metadata) |
| Reasons for not planning | Businesses with no plans | Confirmed (metadata) |
| 2026 barriers | Probably all respondents | Inferred, not documented |
| `ai_impact_2024` | Probably businesses that used AI | Inferred. Each question's levels sum to 100 for Canada, all industries. |

Do not chart the 2025 reasons and the 2026 barriers on one axis. The wording and the base differ.

### 3.5 Known issues and how they were handled
- **Label drift:** handled. `label_map.csv` covers `ai_use` (3 rules) and `ai_reasons` (6 rules). `fix_wording` handles `ai_plans` (5 text replacements). `check_no_drift` runs on every group.
- **Whitespace** in column names and labels: stripped in the loader.
- **Two question columns** (`0823`, `0997`): second column stored as `level`, prefix removed.
- **Mixed questions** (`0826`): split at the last comma into `answer` and `level`.
- **Quality:** 2024 and 2025 type estimates are mostly grade B. Treat small year-to-year changes as noise.
- **Reference windows:** Q2 2024 covers April 2023 to May 2024. Q2 2026 covers April 2025 to May 2026. Q3 2025 planned use covers July 2025 to August 2026.

---

## 4. Statistics Canada: SDTIU raw tables (3 files)

| File | Content | Raw rows |
|---|---|---|
| `22100117` | 17 ICTs used (cloud, CRM, ERP, big data, AI, IoT and others) | 6,736 |
| `22100120` | 8 web presence types | 3,205 |
| `22100123` | 2 online sales and purchasing indicators | 842 |

- **Grain:** year x geography x NAICS industry x enterprise size x question. Years 2019, 2021, 2023.
- **Missing values:** about 1%.
- **Known issues:**
  - 2019 and 2021 have detailed industries (including 5415, 5416, 5418, 518). 2023 has only 19 broad sectors, with names identical to 2019.
  - "Total, all enterprises" excludes micro firms.
  - 160 `TERMINATED = t` rows are old retail codes (442, 443, 451, 453, 454). Dropped.
  - Answer coverage changes by year ("Quantum technologies" only in 2023, "Email marketing" not in 2019). These are real survey changes, not drift.
  - Size groups use full-time employees. CSBC uses T4 employees, so the crosswalk is approximate.

---

## 5. CanadaBuys raw files

Each file is one fiscal year. 2026-27 is partial. Most columns come in English/French pairs. Multi-value fields hold several values in one cell, each starting with `*` and separated by line breaks.

### 5.1 Tender notices (18,293 rows, 68 columns)
- **Grain:** one row per notice. `reference_number` is unique. 16,894 distinct solicitation numbers.
- **Duplicates:** 1,130 solicitation numbers appear more than once (2,529 rows). 1,049 of those have different titles across rows, so rows are not simple copies.
- **Notice types:** RFP 10,329, RFP against supply arrangement 2,350, request for standing offer 1,574, advance contract award notice 973, invitation to qualify 935, request for information 641.
- **Top buyers:** PSPC 6,423, National Defence 2,410, Shared Services Canada 715, NRC 480.
- **Status:** 16,916 expired, 1,377 cancelled.
- **Dates:** publication 2024-04-01 to 2026-11-25. 12 notices close before they open. One closes decades later.
- **Known issues:**
  - No dollar values.
  - `gsin` about 96% empty. About 1,100 `unspsc` cells hold only `*`.
  - Buyer province written over 100 ways (Quebec, Québec, QC, ON, "Ontario ", Ontatio, and so on).
  - About 65% of descriptions contain line breaks, and some contain HTML codes.
  - Contact fields hold personal names, emails and phone numbers.

### 5.2 Award notices (19,598 rows, 81 columns)
- **Grain:** one row per award notice, including amendments.
- **Key columns:** `contractAmount`, `totalContractValue`, `contractCurrency`, `instrumentType`, `amendmentType`, `supplierLegalName` (10,445 distinct), supplier city and province, `solicitationNumber`, `contractNumber`, buyer.
- **Known issues:**
  - `instrumentType` 34% null. Contract 6,396, supply arrangement 2,632, standing offer 2,418, contract against supply arrangement 1,055, task authorization 398.
  - About 49% of amounts are zero (standing offers and arrangements).
  - Mostly CAD, with some USD, EUR, GBP and blanks.
  - Amounts range from about -$47M to about $13B. Use medians and percentiles.

### 5.3 Contract history (15,814 rows, 92 columns)
- **Grain:** contract records including amendments. 10,671 distinct contract numbers.
- **Scope:** PSPC contracts only.
- **Amounts:** CAD only, about 87% non-null, median about $45.7K, 90th percentile about $1.5M, range about -$100M to $13B.
- **Known issues:**
  - `supplierEmployeeCount` mixes bands ("20 to 49 employees") with plain numbers, and is about 33% null.
  - Many empty columns. Address fields contain `<br>` tags.
  - Keep the latest amendment per contract before summing dollars.

---

## 6. Joins and keys

| Join | Key | Notes |
|---|---|---|
| Tenders to awards | `solicitation_number` | About 55% of awards match. `reference_number` does not match. |
| Awards to contract history | `contractNumber` | Confirmed: 10,179 of 10,671 contract-history numbers (95%) appear in awards. |
| Contract history to tenders | `solicitationNumber` | About 55% match. |
| StatCan tables to each other | `label_map.csv`, `fix_wording` | Labels harmonized in cleaning |
| SDTIU to CSBC | NAICS code and size crosswalk | Size definitions differ slightly |
| StatCan to CanadaBuys | Hand-built `industry_map.csv` (to build) | No shared key. Link by segment and period. |

**Period alignment:** CSBC Q2 2025 and Q2 2026 overlap with CanadaBuys FY2024-25 and FY2025-26. No tender data matches Q2 2024.

---

## 7. Custom tables (`data/custom/`)

| File | Columns | Purpose |
|---|---|---|
| `label_map.csv` | column, raw_label, clean_label | Harmonizes StatCan labels across survey years |
| `competitor_segments.csv` | supplier_key, display_name, segment, notes | Segment for the top federal digital services suppliers. `supplier_key` is the normalized name used in query 33 (lowercase, no punctuation, no Inc/Ltd/LLP). Segments assigned by the analyst from public company descriptions; "Unclassified" means not yet checked. |
| `ai_use_case_scores.csv` | use_case_id, use_case, category, demand_score, fit_score, effort_score, risk_score, evidence, example_tools | Eight AI use cases scored 1 to 5. Scores are analyst judgments; `evidence` names the queries behind each demand score. Used by query 34. |

---

## 8. Open questions

- Type-share denominator for the AI use tables is inferred, not documented (see 3.4).
- Precision of `is_digital`
- Which group is missing from `ai_changes_2026` (66 groups instead of 67).
- Nine of the top suppliers in `competitor_segments.csv` are still "Unclassified".

## 9. Change log

- 2026-12-01: first version, from profiling outputs and metadata.
- 2026-12-02: confirmed F and `..` rows already have empty values. Label drift handled for `ai_use` and `ai_reasons`.
- 2026-12-03: `ai_plans` drift handled with `fix_wording`. `group` renamed to `business_group`.
- 2026-12-06: remaining CSBC tables cleaned (`level` column added). SDTIU cleaned into `digital_baseline`. Tenders cleaned into `tenders.parquet`.
- 2026-12-07: awards and contract history cleaned into `awards.parquet` and `contracts.parquet`.
- 2026-12-09: added custom tables `competitor_segments.csv` and `ai_use_case_scores.csv`.
