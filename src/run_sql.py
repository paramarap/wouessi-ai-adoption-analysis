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
for csv_file in PROCESSED.glob("*.csv"):
    con.execute(
        f"CREATE VIEW {csv_file.stem} AS SELECT * FROM read_csv_auto('{csv_file}')"
    )

query = Path(sys.argv[1]).read_text()
con.sql(query).show(max_width=200, max_rows=50)
