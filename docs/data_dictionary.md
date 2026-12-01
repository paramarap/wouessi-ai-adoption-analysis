# Data Dictionary

What each dataset contains, how it is structured, and where it can mislead. Provenance (URLs, download dates, licences) is in `data_sources.md`. This file describes content and quality.

**Status:** profiled with `src/profile_csv.py` (outputs in `docs/profiles/`), not yet cleaned.
**Labels:** *Confirmed* = seen in the files or metadata. *Inferred* = reasoned from the values, not stated by the publisher. *To verify* = not yet checked.

---

## 1. How the datasets fit together

| Layer | Datasets | Question |
|---|---|---|
| AI adoption and barriers | 13 CSBC tables | Who adopts AI, which types, what holds firms back |
| Digital maturity | 3 SDTIU tables | Cloud, CRM, web presence by industry and size |
| Public demand | CanadaBuys tender notices | How many digital and AI related RFPs exist |
| Winners and contract size | CanadaBuys awards and contract history | Who wins work, typical contract values |
| Wouessi side | `data/custom/` tables (to be built) | Competitors, use-case scoring |

**Hard limits**
- StatCan tables hold percentages only, never counts of firms.
- Tender notices hold no dollar values.
- CanadaBuys covers federal procurement only, and contract history covers PSPC contracts only.
- No data about Wouessi's own revenue or costs, so savings and profit figures need labeled assumptions.

---

## 2. Statistics Canada: CSBC tables (13 files)

### 2.1 Shared structure
- **Grain:** one row per geography, business group, answer, and year (and extent level in `33100823`).
- **Columns:** `REF_DATE`, `GEO`, `DGUID`, `Business characteristics`, one long question column, `UOM`, `UOM_ID`, `SCALAR_FACTOR`, `SCALAR_ID`, `VECTOR`, `COORDINATE`, `VALUE`, `STATUS`, `SYMBOL`, `TERMINATED`, `DECIMALS`.
- **Unit:** percent. `VALUE` is a percentage of a base that differs by table (see 2.4).
- **Geography:** 14 values (Canada plus provinces and territories). Ontario is included.
- **Row check:** `33101167` has 18,760 rows = 14 geographies x 67 business groups x 20 answers. Ontario has 1,340 rows (67 x 20).
- **Missing values:** `VALUE` is null in roughly 12% to 40% of rows depending on the table (about 29% in `33101167`), mostly because of suppression in small groups.
- **Quality grades (`STATUS`):** A to D quality grades, E use with caution, F too unreliable (suppressed), `..` not available, `x` suppressed. Planned rule: drop F, `..` and `x`, flag E.

### 2.2 The 67 "Business characteristics" members
One column mixes 8 separate dimensions. Each starts with a total row, followed by its categories.

| Dimension | Members | In scope |
|---|---|---|
| Industry (NAICS) | total + 16 sectors | Yes (focus on 51, 54, 56 plus the total) |
| Employee size | total + 4 (1 to 4, 5 to 19, 20 to 99, 100+) | Yes |
| Organization type | total + 5 (government, private, non-profit, plus subtypes) | Yes |
| Business age | total + 4 | Yes |
| Urban/rural | total + 2 | Yes |
| Majority ownership | total + 6 | No |
| Visible minority ownership | total + 12 | No |
| International activity | total + 10 | No |

The metadata file's `Parent Member ID` gives this structure (blank parent = dimension total), so `dim_map.csv` can be built from it.

### 2.3 Tables

| File | Table | Period | Content |
|---|---|---|---|
| `33100825` | 33-10-0825-01 | Q2 2024 | AI use (Yes/No) plus 18 application types |
| `33101004` | 33-10-1004-01 | Q2 2025 | Same structure |
| `33101167` | 33-10-1167-01 | Q2 2026 | Same structure |
| `33100878` | 33-10-0878-01 | Q3 2024 | Planned AI use plus planned types (18 types and "unknown") |
| `33101045` | 33-10-1045-01 | Q3 2025 | Same structure |
| `33100879` | 33-10-0879-01 | Q3 2024 | Reasons for not planning to use AI (11 answers) |
| `33101046` | 33-10-1046-01 | Q3 2025 | Same structure |
| `33101169` | 33-10-1169-01 | Q2 2026 | Barriers limiting AI use (9 answers) |
| `33101168` | 33-10-1168-01 | Q2 2026 | Training and staffing changes due to AI (5 answers) |
| `33100823` | 33-10-0823-01 | Q2 2024 | 10 adoption challenges x 6 extent levels (56,280 rows) |
| `33100826` | 33-10-0826-01 | Q2 2024 | Two questions in one column: extent AI reduced tasks (4 levels), impact on total employment (3 levels) |
| `33100827` | 33-10-0827-01 | Q2 2024 | 9 changes made when using AI |
| `33100997` | 33-10-0997-01 | Q2 2025 | 4 digital infrastructure investment types x 5 importance levels (only the AI tools row is relevant) |

**The 18 AI application types:** machine learning, natural language processing, virtual agents or chatbots, speech or voice recognition, recommendation systems, large language models, text analytics, data analytics, neural network, augmented reality, decision making systems, deep learning, image or pattern recognition, machine or computer vision, robotic process automation, biometrics, marketing automation, other.

### 2.4 Denominators (who the percentage is of)

| Table group | Base | Status |
|---|---|---|
| Yes / No for AI use | All businesses | Confirmed (Yes + No = 100) |
| Application types used (`33100825`, `33101004`, `33101167`) | Businesses that used AI | Inferred. In `33101167`, Canada, sector 54: "data analytics" is 48.6 but overall AI use is 32.4, so types cannot be shares of all firms. Not stated in the metadata. |
| Planned types (`33100878`, `33101045`) | Businesses that plan to use AI | Confirmed (metadata note) |
| Reasons for not planning (`33100879`, `33101046`) | Businesses with no plans | Confirmed (metadata note) |
| 2026 barriers (`33101169`) | Probably all respondents | Inferred, no base documented |

Do not chart the 2025 reasons and the 2026 barriers on one axis. The wording and the base differ.

### 2.5 Known issues
- **Label drift across years:** "chat bots" vs "chatbots", "other" vs "other type", "AI is too expensive" vs "Artificial intelligence (AI) is too expensive", "plans to use AI" vs "plans to use artificial intelligence (AI)", and a missing space in "(AI)application". Needs a `label_map.csv`.
- **Whitespace** in some column names and labels. Strip before use.
- **Quality:** 2024 and 2025 type estimates are mostly grade B. Treat small year-to-year changes as noise.
- **`33100826`** needs to be split into its two questions.
- **Reference windows (from metadata):** Q2 2024 covers April 2023 to May 2024, Q2 2026 covers April 2025 to May 2026, Q3 2025 planned use covers July 2025 to August 2026.

---

## 3. Statistics Canada: SDTIU tables (3 files)

| File | Table | Content | Rows |
|---|---|---|---|
| `22100117` | 22-10-0117-01 | 17 ICTs used (cloud, CRM, ERP, big data, AI, IoT, blockchain, and others) | 6,736 |
| `22100120` | 22-10-0120-01 | 8 web presence types | 3,205 |
| `22100123` | 22-10-0123-01 | 2 online sales and purchasing indicators | 842 |

- **Grain:** year x geography x NAICS industry x enterprise size x question. Years: 2019, 2021, 2023.
- **Missing values:** about 1% null.
- **Known issues:**
  - 2019 and 2021 have 106 detailed industries (including 5415 computer systems design, 5416 consulting, 5418 advertising, 518 data processing and hosting). 2023 has only 19 broad sectors.
  - "Total, all enterprises" excludes micro firms.
  - 160 rows are flagged `TERMINATED = t` (discontinued series).
  - Size groups use full-time employees (micro 0 to 4, small 5 to 19, medium 20 to 99, large 100+). CSBC uses T4 employees, so the crosswalk is approximate.

---

## 4. CanadaBuys

All files are one fiscal year each (2024-25, 2025-26, 2026-27). The last is partial. Many columns come in English/French pairs (`-eng`, `-fra`), so the French duplicates can be dropped. Multi-value fields (`unspsc`, `procurementCategory`, `gsin`, `regionsOfDelivery`) hold several values separated by `*` in one cell.

### 4.1 Tender notices (18,293 rows, 68 columns)
- **Grain:** one row per notice. 16,894 distinct solicitation numbers, so some solicitations repeat (amendments or republished notices).
- **Key columns:** `referenceNumber`, `solicitationNumber`, `title`, `tenderDescription`, `publicationDate`, `tenderClosingDate`, `noticeType`, `procurementMethod`, `selectionCriteria`, `procurementCategory`, `unspsc` and its description, `contractingEntityName`, buyer province, `tenderStatus`, `amendmentNumber`.
- **Notice types:** RFP 10,329, RFP against supply arrangement 2,350, request for standing offer 1,574, advance contract award notice 973, invitation to qualify 935, request for information 641, others small.
- **Categories (approximate):** services about 8,100, goods about 7,700, construction about 2,300.
- **Top buyers:** PSPC 6,423, National Defence 2,410, Shared Services Canada 715, NRC 480.
- **Status:** 16,916 expired, 1,377 cancelled. No open tenders.
- **Date range:** publication dates 2024-04-01 to 2026-11-25.
- **Known issues:**
  - No dollar values.
  - `gsin` is about 96% empty. About 1,100 `unspsc` cells hold only `*`. Combine UNSPSC with title and description keywords when filtering for IT and digital work.
  - Province names are inconsistent (Quebec, Québec, QC, ON, Ontario).
  - About 65% of descriptions contain line breaks, and some contain HTML codes. Line counts do not equal row counts.
  - Keyword filters can be noisy (short terms match inside other words). Check a sample by hand.

### 4.2 Award notices (19,598 rows, 81 columns)
- **Grain:** one row per award notice, including amendments.
- **Key columns:** `contractAmount`, `totalContractValue`, `contractCurrency`, `instrumentType`, `amendmentType`, `supplierLegalName` (10,445 distinct), supplier city and province, `solicitationNumber`, `contractNumber`, buyer.
- **Known issues:**
  - `instrumentType` is 34% null. Types present: contract 6,396, supply arrangement 2,632, standing offer 2,418, contract against supply arrangement 1,055, task-authorization contract 398.
  - About 49% of amounts are zero (standing offers and arrangements).
  - Currencies: mostly CAD, with some USD, EUR, GBP and blanks.
  - Amounts range from about -$47M to about $13B. Use medians and percentiles, not means.
  - About 55% of awards link to a tender on `solicitationNumber`.

### 4.3 Contract history (15,814 rows, 92 columns)
- **Grain:** one row per contract record, including amendments. 10,671 distinct contract numbers.
- **Scope:** only 2 values for contracting entity, both PSPC. This is **PSPC contracts only**, not all federal procurement.
- **Key columns:** `contractAmount`, `totalContractValue`, `supplierLegalName`, `supplierStandardizedName` (81% null), `supplierEmployeeCount`, supplier province, `contractAwardDate`, `procurementNumber`.
- **Amounts:** CAD only, about 87% non-null, median about $45.7K, 90th percentile about $1.5M, minimum about -$100M, maximum about $13B.
- **Known issues:**
  - `supplierEmployeeCount` mixes bands ("20 to 49 employees") with plain numbers ("10", "25"), and is about 33% null. Parse both formats before analysis.
  - Many columns are empty. Address fields contain `<br>` tags.
  - Keep the latest amendment per contract before summing dollars.

---

## 5. Joins and keys

| Join | Key | Notes |
|---|---|---|
| Tenders to awards | `solicitationNumber` | About 55% of awards match. `referenceNumber` does not match between them. |
| Awards to contract history | `contractNumber` or `procurementNumber` | To verify. Check overlap first. |
| StatCan tables to each other | `dim_map`, `label_map` | Needed because labels and members drift across years |
| SDTIU to CSBC | NAICS code and size crosswalk | Size definitions differ slightly |
| StatCan to CanadaBuys | Hand-built `industry_map.csv` | No shared key. Link by industry segment and period. |

**Period alignment:** CSBC Q2 2025 and Q2 2026 overlap with CanadaBuys FY2024-25 and FY2025-26. There is no tender data matching Q2 2024.

---

## 6. Open questions

- Confirm the type-share denominator for the AI use tables (inferred, see 2.4).
- Confirm the join key between awards and contract history.
- Check how `unspsc` and title keywords combine for a clean IT and digital filter, and measure its precision on a sample.
- Check why SDTIU 2023 has no detailed industries (suppression or a classification change).

## 7. Change log

- 2026-12-01: first version, written from profiling outputs and metadata.