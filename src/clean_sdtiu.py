from pathlib import Path

import pandas as pd

from clean_statcan import PROCESSED, RAW_STATCAN, STANDARD_COLS

SDTIU_TABLES = ["22100117", "22100120", "22100123"]

NAICS_COL = "North American Industry Classification System (NAICS)"
SIZE_COL = "Size of enterprise"


def load_sdtiu(path):
    """Read one SDTIU table and return a tidy DataFrame."""
    table_id = Path(path).stem
    df = pd.read_csv(path, encoding="utf-8-sig", low_memory=False)
    df.columns = df.columns.str.strip()

    # drop discontinued series (old retail NAICS codes)
    df = df[df["TERMINATED"] != "t"]

    question_cols = [
        col
        for col in df.columns
        if col not in STANDARD_COLS and col not in (NAICS_COL, SIZE_COL)
    ]
    assert len(question_cols) == 1, (
        f"{table_id}: expected 1 question column, found {len(question_cols)}"
    )

    df = df.rename(
        columns={
            "REF_DATE": "ref_date",
            NAICS_COL: "industry",
            SIZE_COL: "enterprise_size",
            question_cols[0]: "answer",
            "VALUE": "value",
            "STATUS": "status",
        }
    )

    for col in ["industry", "enterprise_size", "answer"]:
        df[col] = df[col].astype("string").str.strip()

    # "Computer systems design and related services [5415]" -> name + code
    df["naics_code"] = df["industry"].str.extract(r"\[(.+?)\]")[0]
    df["industry"] = df["industry"].str.replace(r"\s*\[.+?\]$", "", regex=True)

    df["table_id"] = table_id

    keep_cols = [
        "table_id", "ref_date", "industry", "naics_code",
        "enterprise_size", "answer", "value", "status",
    ]
    df = df[keep_cols]
    df = df.dropna(subset=["value"])
    return df


if __name__ == "__main__":
    frames = [load_sdtiu(RAW_STATCAN / f"{t}.csv") for t in SDTIU_TABLES]
    for t, f in zip(SDTIU_TABLES, frames):
        print(t, f.shape)
    digital = pd.concat(frames, ignore_index=True)
    digital.to_csv(PROCESSED / "digital_baseline.csv", index=False)
    print("digital_baseline", digital.shape)
    print(digital.groupby("ref_date")["industry"].nunique())