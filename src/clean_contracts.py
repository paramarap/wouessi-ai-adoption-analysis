import pandas as pd

from clean_tenders import (
    DIGITAL_KEYWORDS,
    DIGITAL_UNSPSC,
    FISCAL_YEARS,
    PROCESSED,
    RAW_CANADABUYS,
    clean_multi,
    clean_text,
    standardize_province,
)

# instruments that commit real money (standing offers and supply
# arrangements are ceilings or lists of qualified suppliers, not spend)
SPEND_INSTRUMENTS = {"Contract", "Contract against SA", "Task Authorization Based Contract"}

# columns shared by award notices and contract history
COMMON_COLUMNS = {
    "referenceNumber-numeroReference": "reference_number",
    "solicitationNumber-numeroSollicitation": "solicitation_number",
    "contractNumber-numeroContrat": "contract_number",
    "amendmentNumber-numeroModification": "amendment_number",
    "amendmentType-typeModification-eng": "amendment_type",
    "title-titre-eng": "title",
    "publicationDate-datePublication": "publication_date",
    "contractAwardDate-dateAttributionContrat": "award_date",
    "contractStartDate-contratDateDebut": "start_date",
    "contractEndDate-dateFinContrat": "end_date",
    "contractAmount-montantContrat": "amendment_amount",
    "totalContractValue-valeurTotaleContrat": "total_value",
    "contractCurrency-contratMonnaie": "currency",
    "instrumentType-typeInstrument-eng": "instrument_type",
    "procurementCategory-categorieApprovisionnement": "procurement_category",
    "procurementMethod-methodeApprovisionnement-eng": "procurement_method",
    "noticeType-avisType-eng": "notice_type",
    "unspsc": "unspsc",
    "unspscDescription-eng": "unspsc_description",
    "supplierLegalName-nomLegalFournisseur-eng": "supplier_name",
    "supplierAddressProvince-fournisseurAdresseProvince-eng": "supplier_province",
    "supplierAddressCountry-fournisseurAdressePays-eng": "supplier_country",
    "contractingEntityName-nomEntitContractante-eng": "buyer",
    "fiscal_year": "fiscal_year",
}

AWARD_COLUMNS = {
    **COMMON_COLUMNS,
    "awardStatus-attributionStatut-eng": "status",
}

CONTRACT_COLUMNS = {
    **COMMON_COLUMNS,
    "procurementNumber-numeroApprovisionnement": "procurement_number",
    "supplierEmployeeCount-fournisseurNombreEmployes-eng": "supplier_employees_raw",
    "endUserEntitiesName-nomEntitesUtilisateurFinal-eng": "end_user",
}


def load_canadabuys(file_part):
    """Read the three fiscal-year files of one CanadaBuys dataset."""
    frames = []
    for fy in FISCAL_YEARS:
        path = RAW_CANADABUYS / f"{fy}-{file_part}.csv"
        df = pd.read_csv(path, encoding="utf-8-sig", low_memory=False)
        df["fiscal_year"] = fy
        frames.append(df)
    return pd.concat(frames, ignore_index=True)


def clean_common(df, columns):
    """Cleaning steps shared by awards and contracts."""
    df = df[list(columns)].rename(columns=columns)

    # text
    for col in ["title", "supplier_name", "buyer", "supplier_country"]:
        df[col] = clean_text(df[col])
    for col in ["unspsc", "unspsc_description", "procurement_category"]:
        df[col] = clean_multi(df[col])
    df["supplier_province"] = standardize_province(df["supplier_province"])

    # numbers and dates
    df["amendment_number"] = pd.to_numeric(df["amendment_number"], errors="coerce")
    for col in ["amendment_amount", "total_value"]:
        df[col] = pd.to_numeric(df[col], errors="coerce")
    df["value_cad"] = df["total_value"].where(
        (df["currency"] == "CAD") & (df["total_value"] > 0)
    )
    for col in ["publication_date", "award_date", "start_date", "end_date"]:
        df[col] = pd.to_datetime(df[col].astype("string").str[:10], errors="coerce")

    # flags
    df["is_amendment"] = df["amendment_type"].eq("Amendment")
    df["is_spend"] = df["instrument_type"].isin(SPEND_INSTRUMENTS) & df["value_cad"].notna()
    df["is_services"] = df["procurement_category"].str.contains(r"\bSRV\b", na=False)
    df["digital_by_code"] = df["unspsc"].str.contains(DIGITAL_UNSPSC, na=False)
    df["digital_by_keyword"] = df["title"].str.contains(DIGITAL_KEYWORDS, case=False, na=False)
    df["is_digital"] = df["digital_by_code"] | df["digital_by_keyword"]
    return df


def flag_latest(df, keys):
    """True for the last amendment of each contract (by keys)."""
    df = df.sort_values(keys + ["amendment_number", "publication_date"])
    df["is_latest"] = (
        ~df.duplicated(keys, keep="last")
        | df["contract_number"].isna()
    )
    return df.reset_index(drop=True)


def employee_band(raw):
    """'20 to 49 employees', '25', 'Self-employed' -> CSBC-style size band."""
    text = raw.astype("string").str.lower()
    low = pd.to_numeric(text.str.extract(r"(\d+)")[0], errors="coerce")
    low = low.where(~text.str.contains("self-employed", na=False), 1)
    return pd.cut(
        low,
        bins=[0, 4, 19, 99, 499, float("inf")],
        labels=["1 to 4", "5 to 19", "20 to 99", "100 to 499", "500 or more"],
    ).astype("string")


def clean_awards(df):
    """Clean award notices and flag the latest row per contract and supplier."""
    df = clean_common(df, AWARD_COLUMNS)
    return flag_latest(df, ["contract_number", "supplier_name"])


def clean_contracts(df):
    """Clean contract history, add supplier size, flag the latest amendment."""
    df = clean_common(df, CONTRACT_COLUMNS)
    df["supplier_size"] = employee_band(df["supplier_employees_raw"])
    df = df.drop(columns="supplier_employees_raw")
    return flag_latest(df, ["contract_number"])


if __name__ == "__main__":
    awards = clean_awards(load_canadabuys("awardNotice-avisAttribution"))
    awards.to_parquet(PROCESSED / "awards.parquet", index=False)
    print("awards", awards.shape, "latest:", awards["is_latest"].sum(),
          "with CAD value:", awards["value_cad"].notna().sum(),
          "digital:", awards["is_digital"].sum())

    contracts = clean_contracts(load_canadabuys("contractHistory-contratsOctroyes"))
    contracts.to_parquet(PROCESSED / "contracts.parquet", index=False)
    print("contracts", contracts.shape, "latest:", contracts["is_latest"].sum(),
          "with CAD value:", contracts["value_cad"].notna().sum(),
          "digital:", contracts["is_digital"].sum())
    print(contracts.loc[contracts["is_latest"], "supplier_size"].value_counts(dropna=False))