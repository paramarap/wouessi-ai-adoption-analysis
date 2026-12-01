import sys
import pandas as pd

if len(sys.argv) != 2:
    print("Usage: python src/profile_csv.py <path to csv>")
    sys.exit(1)

path = sys.argv[1]
df = pd.read_csv(path, encoding="utf-8-sig", low_memory = False)

print("File:", path)
print("Rows:", len(df))
print("Columns:", len(df.columns))

print("\nColumn summary")
for col in df.columns:
    null_pct = df[col].isna().mean() * 100
    n_unique = df[col].nunique()
    print(f"{col[:60]:60} nulls {null_pct:5.1f}%  unique {n_unique}")

if "STATUS" in df.columns:
    print("\nSTATUS counts")
    print(df["STATUS"].fillna("blank").value_counts())