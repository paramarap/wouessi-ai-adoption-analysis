## pandas

### Reading CSVs Safely
- `encoding="utf-8-sig"`: Decodes UTF-8 text while stripping an optional Byte Order Mark (`\ufeff`) at the start of the file (common in StatCan and Excel CSV exports). Without it, the first column header gets prefixed with `\ufeff`.
- `low_memory=False`: Forces pandas to read the entire CSV before guessing column data types, preventing mixed-type warnings on large files.