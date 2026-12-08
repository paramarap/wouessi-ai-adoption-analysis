import html
from pathlib import Path

import pandas as pd

REPO_ROOT = Path(__file__).resolve().parent.parent
RAW_CANADABUYS = REPO_ROOT / "data" / "raw" / "canadabuys"
PROCESSED = REPO_ROOT / "data" / "processed"

FISCAL_YEARS = ["2024-2025", "2025-2026", "2026-2027"]

# raw column name -> short name (anything not listed here is dropped)
TENDER_COLUMNS = {
    "referenceNumber-numeroReference": "reference_number",
    "solicitationNumber-numeroSollicitation": "solicitation_number",
    "amendmentNumber-numeroModification": "amendment_number",
    "title-titre-eng": "title",
    "tenderDescription-descriptionAppelOffres-eng": "description",
    "publicationDate-datePublication": "publication_date",
    "tenderClosingDate-appelOffresDateCloture": "closing_date",
    "expectedContractStartDate-dateDebutContratPrevue": "expected_start_date",
    "expectedContractEndDate-dateFinContratPrevue": "expected_end_date",
    "tenderStatus-appelOffresStatut-eng": "status",
    "noticeType-avisType-eng": "notice_type",
    "procurementMethod-methodeApprovisionnement-eng": "procurement_method",
    "selectionCriteria-criteresSelection-eng": "selection_criteria",
    "procurementCategory-categorieApprovisionnement": "procurement_category",
    "unspsc": "unspsc",
    "unspscDescription-eng": "unspsc_description",
    "regionsOfDelivery-regionsLivraison-eng": "regions_of_delivery",
    "contractingEntityName-nomEntitContractante-eng": "buyer",
    "contractingEntityAddressProvince-entiteContractanteAdresseProvince-eng": "buyer_province",
    "fiscal_year": "fiscal_year",
}

# normalized spelling -> standard province name
PROVINCE_MAP = {
    "ontario": "Ontario", "on": "Ontario", "ont": "Ontario",
    "onatrio": "Ontario", "ontraio": "Ontario", "ontatio": "Ontario",
    "ontarion": "Ontario", "on ontario": "Ontario",
    "quebec": "Quebec", "qc": "Quebec", "qubec": "Quebec",
    "quebec quebec": "Quebec",
    "alberta": "Alberta", "ab": "Alberta",
    "british columbia": "British Columbia", "bc": "British Columbia",
    "saskatchewan": "Saskatchewan", "sk": "Saskatchewan",
    "sasktchewan": "Saskatchewan",
    "manitoba": "Manitoba", "mb": "Manitoba",
    "new brunswick": "New Brunswick", "nb": "New Brunswick",
    "nouveau brunswick": "New Brunswick",
    "nova scotia": "Nova Scotia", "ns": "Nova Scotia",
    "prince edward island": "Prince Edward Island", "pe": "Prince Edward Island",
    "pei": "Prince Edward Island",
    "newfoundland and labrador": "Newfoundland and Labrador",
    "newfoundland": "Newfoundland and Labrador", "nl": "Newfoundland and Labrador",
    "terre neuve et labrador": "Newfoundland and Labrador",
    "northwest territories": "Northwest Territories", "nt": "Northwest Territories",
    "nunavut": "Nunavut",
}

# UNSPSC families: 4323 software, 8111 computer services, 8116 IT service delivery
DIGITAL_UNSPSC = r"(?:^|;)(?:4323|8111|8116)"

DIGITAL_KEYWORDS = (
    r"\b(?:website|web site|web development|web portal|web application"
    r"|content management|cms|drupal|wordpress|chatbots?|artificial intelligence"
    r"|machine learning|ai|generative|analytics|dashboards?|power bi"
    r"|business intelligence|digital transformation|software development"
    r"|application development|low-code|no-code)\b"
)


def load_tenders():
    """Read the three fiscal-year tender files into one DataFrame."""
    frames = []
    for fy in FISCAL_YEARS:
        path = RAW_CANADABUYS / f"{fy}-TenderNotice-AvisAppelOffres.csv"
        df = pd.read_csv(path, encoding="utf-8-sig", low_memory=False)
        df["fiscal_year"] = fy
        frames.append(df)
    return pd.concat(frames, ignore_index=True)


def clean_text(series):
    """Decode HTML codes, remove tags, collapse whitespace."""
    s = series.fillna("").map(html.unescape)
    s = s.str.replace(r"<[^>]+>", " ", regex=True)
    s = s.str.replace(r"\s+", " ", regex=True).str.strip()
    return s.replace("", pd.NA)


def clean_multi(series):
    """'*A\\n*B' -> 'A;B' for fields holding several values in one cell."""
    s = series.str.replace("*", "", regex=False)
    s = s.str.replace(r"\s*\n\s*", ";", regex=True).str.strip(" ;")
    return s.replace("", pd.NA)


def standardize_province(series):
    """Map messy province spellings to one standard name."""
    key = (
        series.str.lower()
        .str.replace("é", "e", regex=False)
        .str.replace(r"[^a-z ]", " ", regex=True)
        .str.replace(r"\s+", " ", regex=True)
        .str.strip()
    )
    return key.map(PROVINCE_MAP).fillna("Other or unknown")


def clean_tenders(df):
    """Select, rename, clean and flag the tender notices."""
    df = df[list(TENDER_COLUMNS)].rename(columns=TENDER_COLUMNS)

    # text fields
    df["title"] = clean_text(df["title"])
    df["description"] = clean_text(df["description"])
    for col in ["unspsc", "unspsc_description", "procurement_category", "regions_of_delivery"]:
        df[col] = clean_multi(df[col])
    df["buyer_province"] = standardize_province(df["buyer_province"])

    # dates
    for col in ["publication_date", "closing_date", "expected_start_date", "expected_end_date"]:
        df[col] = pd.to_datetime(df[col].str[:10], errors="coerce")
    days = (df["closing_date"] - df["publication_date"]).dt.days
    df["response_days"] = days.where(days.between(0, 365))

    # flags
    df["is_services"] = df["procurement_category"].str.contains(r"\bSRV\b", na=False)
    df["digital_by_code"] = df["unspsc"].str.contains(DIGITAL_UNSPSC, na=False)
    df["digital_by_keyword"] = df["title"].str.contains(DIGITAL_KEYWORDS, case=False, na=False)
    df["is_digital"] = df["digital_by_code"] | df["digital_by_keyword"]

    # latest notice per solicitation (for counting distinct opportunities)
    df = df.sort_values(["solicitation_number", "publication_date", "amendment_number"])
    df["is_latest"] = (
        ~df.duplicated("solicitation_number", keep="last")
        | df["solicitation_number"].isna()
    )

    return df.reset_index(drop=True)


if __name__ == "__main__":
    tenders = clean_tenders(load_tenders())
    tenders.to_parquet(PROCESSED / "tenders.parquet", index=False)
    print(tenders.shape)
    print("latest notices:", tenders["is_latest"].sum())
    print("digital:", tenders["is_digital"].sum(),
          "by code:", tenders["digital_by_code"].sum(),
          "by keyword:", tenders["digital_by_keyword"].sum())
    print(tenders["buyer_province"].value_counts().head(8))