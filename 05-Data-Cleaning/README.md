# 05-Data-Cleaning

## Project Overview

**Raw Football Scouting Data Remediation** — a self-contained PostgreSQL project focused on transforming a notoriously messy real-world scrape (`fifa21 raw data v2.csv`) into a strongly typed, deduplicated, analysis-ready table using pure PostgreSQL SQL.

## Dataset

- **Source:** [FIFA 21 Messy, Raw Dataset for Cleaning / Exploring](https://www.kaggle.com/datasets/yagunnersya/fifa-21-messy-raw-dataset-for-cleaning-exploring) (`yagunnersya/fifa-21-messy-raw-dataset-for-cleaning-exploring`)
- **Primary File:** `fifa21 raw data v2.csv` (~18,979 rows, 77 columns, ~8.4 MB)
- **Download via Kaggle CLI:**

```bash
mkdir -p data/raw
kaggle datasets download -d yagunnersya/fifa-21-messy-raw-dataset-for-cleaning-exploring -p data/raw --unzip
```

## Files

| File | Description |
| :--- | :--- |
| `schema.sql` | Staging table (`fifa21_raw` with all-`TEXT` columns to absorb dirty input), target clean table (`players_clean`), and `\copy` loader from `data/raw/fifa21 raw data v2.csv`. |
| `queries.sql` | Numbered PostgreSQL pipeline: dirty-data profiling, deduplication, currency parsing (`€103.5M`/`560K`), mixed-unit conversion (`6'2"`/`188cm`, `183lbs`/`77kg`), star-glyph stripping (`4 ★`), whitespace/newline cleanup, date parsing, `CASE` standardization, `NULL` imputation, `INSERT` into `players_clean`, and post-clean validation checks. |

## How to Run

```bash
createdb mastering_sql_05
psql -d mastering_sql_05 -f schema.sql
psql -d mastering_sql_05 -f queries.sql
```

## Topics Covered

- `NULL` handling (`COALESCE`, `NULLIF`, `IS NULL` / `IS NOT NULL`)
- `CASE` conditional standardization and bucketing
- String cleaning (`TRIM`, `REGEXP_REPLACE`, `SPLIT_PART`, `REPLACE`, `SUBSTRING`, `INITCAP`)
- Date parsing and contract range extraction (`TO_DATE`, regex year parsing, `INTERVAL`)
- Mixed-unit numeric normalization (`NUMERIC`, imperial-to-metric conversion)
- Deduplication using `ROW_NUMBER()` over natural keys
