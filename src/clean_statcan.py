from pathlib import Path
import pandas as pd

REPO_ROOT = Path(__file__).resolve().parent.parent
RAW_STATCAN = REPO_ROOT / "data" / "raw" / "statcan"
LABEL_MAP = REPO_ROOT / "data" / "custom" / "label_map.csv"
PROCESSED = REPO_ROOT / "data" / "processed"

STANDARD_COLS = {
    "REF_DATE",
    "GEO",
    "DGUID",
    "UOM",
    "UOM_ID",
    "SCALAR_FACTOR",
    "SCALAR_ID",
    "VECTOR",
    "COORDINATE",
    "VALUE",
    "STATUS",
    "SYMBOL",
    "TERMINATED",
    "DECIMALS",
}


def load_statcan(path):
    """Read one StatCan CSBC table and return a tidy DataFrame."""
    table_id = Path(path).stem
    df = pd.read_csv(path, encoding="utf-8-sig", low_memory=False)

    # strip whitespace from column names
    df.columns = df.columns.str.strip()

    # find the question column and assert there is exactly one
    question_cols = [
        col
        for col in df.columns
        if col not in STANDARD_COLS and col != "Business characteristics"
    ]
    assert len(question_cols) == 1, (
        f"{table_id}: expected 1 question column, found {len(question_cols)}"
    )
    question_col = question_cols[0]

    # rename to ref_date, geo, group, answer, value, status
    df = df.rename(
        columns={
            "REF_DATE": "ref_date",
            "GEO": "geo",
            "Business characteristics": "business_group",
            question_col: "answer",
            "VALUE": "value",
            "STATUS": "status",
        }
    )

    # strip whitespace from the text in group and answer
    for col in ["business_group", "answer"]:
        df[col] = df[col].astype("string").str.strip()

    # add a table_id column
    df["table_id"] = table_id

    # keep only these 7 columns
    keep_cols = ["table_id", "ref_date", "geo", "business_group", "answer", "value", "status"]
    df = df[keep_cols]

    # drop rows where value is empty
    df = df.dropna(subset=["value"])

    return df


def apply_label_map(df, map_path=LABEL_MAP):
    """Replace old labels with the standard ones from the lookup file."""
    label_map = pd.read_csv(map_path)
    for col in ["answer", "business_group"]:
        rows = label_map[label_map["column"] == col]
        mapping = dict(zip(rows["raw_label"], rows["clean_label"]))
        df[col] = df[col].replace(mapping)
    return df



TABLE_GROUPS = {
    "ai_use": ["33100825", "33101004", "33101167"],
    "ai_reasons": ["33100879", "33101046"],
    "ai_plans": ["33100878", "33101045"],
    "ai_barriers_2026": ["33101169"],
    "ai_changes_2026": ["33101168"],
    "ai_changes_2024": ["33100827"],
}


WORDING_FIXES = [
    ("(AI)application", "(AI) application"),
    ("Type of AI application planned", "Type of artificial intelligence (AI) application planned"),
    ("does not plan to use AI for", "does not plan to use artificial intelligence (AI) for"),
    ("plans to use AI for", "plans to use artificial intelligence (AI) for"),
    ("Use of AI by", "Use of artificial intelligence (AI) by"),
]


def fix_wording(df):
    for old, new in WORDING_FIXES:
        df["answer"] = df["answer"].str.replace(old, new, regex=False)
    return df


def build_group(table_ids):
    frames = [load_statcan(RAW_STATCAN / f"{t}.csv") for t in table_ids]
    df = pd.concat(frames, ignore_index=True)
    df = fix_wording(df)
    return apply_label_map(df)


def check_no_drift(df, name):
    n_years = df["ref_date"].nunique()
    for col in ["answer", "business_group"]:
        years_per_label = df.groupby(col)["ref_date"].nunique()
        bad = years_per_label[years_per_label < n_years]
        assert bad.empty, f"{name}: label drift in {col}: {list(bad.index)}"


if __name__ == "__main__":
    out_dir = PROCESSED
    out_dir.mkdir(parents=True, exist_ok=True)
    for name, table_ids in TABLE_GROUPS.items():
        df = build_group(table_ids)
        check_no_drift(df, name)
        df.to_csv(out_dir / f"{name}.csv", index=False)
        print(name, df.shape, df["answer"].nunique(), df["business_group"].nunique())
