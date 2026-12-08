import sys
from pathlib import Path

import duckdb

REPO_ROOT = Path(__file__).resolve().parent.parent
PROCESSED = REPO_ROOT / "data" / "processed"

if len(sys.argv) != 2:
    print("Usage: python src/run_sql.py <path to .sql file>")
    sys.exit(1)

con = duckdb.connect()

# every processed CSV becomes a table named after its file
for data_file in sorted(PROCESSED.glob("*.csv")) + sorted(PROCESSED.glob("*.parquet")):
    reader = "read_parquet" if data_file.suffix == ".parquet" else "read_csv_auto"
    con.execute(
        f"CREATE VIEW {data_file.stem} AS SELECT * FROM {reader}('{data_file}')"
    )

query = Path(sys.argv[1]).read_text()
con.sql(query).show(max_width=200, max_rows=50)
