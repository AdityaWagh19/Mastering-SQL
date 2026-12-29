# 05 — Data Cleaning: Raw Football Scouting Data Remediation

Real-world web scrapes rarely arrive analytics-ready: currency symbols, mixed imperial/metric units, embedded newlines, star glyphs, blank strings masquerading as dates, and duplicate IDs routinely break BI dashboards and ML models. This project transforms the **FIFA 21 Messy, Raw Dataset** (**~18,979 rows, 77 raw columns**) from an all-`TEXT` staging table (`fifa21_raw`) into a strongly typed, deduplicated, constrained PostgreSQL table (`players_clean`) using pure SQL. *(Placeholder: exact duplicate counts, conversion stats, and post-clean checks will be filled in after running `queries.sql`.)*

## 1. Dataset Card

- **Source:** [FIFA 21 Messy, Raw Dataset for Cleaning / Exploring](https://www.kaggle.com/datasets/yagunnersya/fifa-21-messy-raw-dataset-for-cleaning-exploring) (`yagunnersya/fifa-21-messy-raw-dataset-for-cleaning-exploring`)
- **Engine:** PostgreSQL 14+
- **Tables & Scale:**

| Table | Role | Approx. Rows | Columns | Primary Key |
| :--- | :--- | ---: | ---: | :--- |
| `fifa21_raw` | Raw staging (`TEXT` for every column) | ~18,979 | 76–77* | *(none — absorbs dirty rows)* |
| `players_clean` | Remediated production table | ~18,979 (deduped) | 28 | `player_id` |

*\*Verify exact CSV header column count in `fifa21 raw data v2.csv` before executing `\copy`.*

- **Key Relationships:** Staging-to-target ELT pipeline (`fifa21_raw → players_clean`).
- **Real-World Data Quality Quirks:**
  - Mixed height units (`188cm` vs. `6'2"`) and mixed weight units (`77kg` vs. `183lbs`).
  - Currency strings with unit suffixes (`€103.5M`, `€560K`, `€0`).
  - Embedded `\r\n` newline characters inside `team_and_contract`.
  - Unicode star glyphs (`4 ★`) inside `weak_foot_stars`, `skill_moves_stars`, and `intl_reputation`.
  - Loan/free-agent contracts mixed with `2018 ~ 2023` year ranges.
  - Blank strings and human-readable dates (`'Jul 1, 2019'`) in date columns.

## 2. Theoretical Foundations

### 2.0 Overview

Production SQL data cleaning follows an **ELT staging pattern**: ingest raw external data into permissive all-`TEXT` staging tables first so `\copy` never aborts on malformed records, profile anomalies declaratively, apply deterministic string/date/regex/`CASE` transformations, deduplicate on natural keys, and insert into strongly typed target tables protected by `CHECK`, `NOT NULL`, and `PRIMARY KEY` constraints.

### 2.1 Three-Valued `NULL` Logic (`COALESCE`, `NULLIF`, `IS NULL`)

- **How it works:** SQL evaluates missing values using three-valued logic (`TRUE`, `FALSE`, `UNKNOWN`). `NULLIF(TRIM(col), '')` converts blank strings to true `NULL`s; `COALESCE(a, b, 'Unknown')` returns the first non-`NULL` argument.
- **Advantages:** Eliminates silent empty-string vs. `NULL` mismatches and prevents division-by-zero errors.
- **Disadvantages:** Over-aggressive imputation (replacing unknown `height_cm` with `0`) corrupts averages and distributions.
- **When to use:** Always convert empty strings to `NULL` before casting or aggregating; impute defaults only when domain-justified.

### 2.2 String Cleaning & Regex (`TRIM`, `REGEXP_REPLACE`, `SPLIT_PART`, `SUBSTRING`, `INITCAP`)

- **How it works:** PostgreSQL POSIX regex functions extract digits (`REGEXP_REPLACE(x, '[^0-9.]', '', 'g')`), collapse whitespace/newlines (`E'[\r\n]+'`), and match structured patterns (`~ '^[0-9]+''[0-9]+"$'`). `SPLIT_PART(str, delim, n)` slices delimited tokens without writing procedural loops.
- **Advantages:** Handles unpredictable scraped strings in pure set-based SQL without Python ETL overhead.
- **Disadvantages:** Regex parsing on millions of rows is CPU-intensive; always verify patterns against edge cases with preview `SELECT` queries before loading.
- **When to use:** Normalizing currency, units, contact strings, and embedded delimiters.

### 2.3 Conditional Standardization (`CASE`)

- **How it works:** Evaluates `WHEN` predicates in strict top-down order and emits the first matching result (or `ELSE`).
- **Advantages:** Essential for branching unit conversions (`cm` vs. `ft'in"`), contract classification (`loan`, `free_agent`, `permanent`), and safe guards before casting.
- **Disadvantages:** Casting inside an unmatched branch can still fail if PostgreSQL evaluates constant expressions unexpectedly — always guard regex formats inside `CASE`.
- **When to use:** Multi-format parsing and categorical standardization.

### 2.4 Date Parsing & `DATE_TRUNC` / Intervals

- **How it works:** `TO_DATE(TRIM(joined), 'Mon DD, YYYY')` converts formatted text dates into native PostgreSQL `DATE` values after guarding with a regex so malformed strings become `NULL` instead of aborting the entire batch.
- **Related syllabus concepts:** `DATE_TRUNC('month', dt)` buckets timestamps cleanly for time-series rollups; `AGE(dt1, dt2)` and `INTERVAL` support calendar-aware arithmetic.

### 2.5 Deduplication with `ROW_NUMBER()`

- **How it works:** Partitions rows by the natural entity key (`player_id`), ranks candidates by completeness (`player_url DESC NULLS LAST, ova DESC NULLS LAST`), and retains only `WHERE rn = 1`.
- **Advantages:** Deterministic, auditable tie-breaking compared to `DISTINCT ON` or blind `DELETE`.
- **When to use:** Resolving duplicate scraped rows or CDC staging bursts before inserting into a PK-constrained table.

## 3. Schema / Query Pipeline Architecture

```mermaid
flowchart LR
    A["fifa21 raw data v2.csv (messy)"] --> B["fifa21_raw (all-TEXT staging)"]
    B --> C["Section 1: Dirty-Data Profiling"]
    C --> D["Section 2: Regex, CASE, Unit & Currency Previews"]
    D --> E["Section 3: ROW_NUMBER() Dedup + Typed Casts"]
    E --> F["players_clean (CHECK + PK constrained)"]
    F --> G["Section 4: Post-Clean Audit"]
```

## 4. Inputs & Outputs

| Query | SQL Technique(s) | Business Question | Target Columns | Expected Output Shape |
| :--- | :--- | :--- | :--- | :--- |
| **Q1.1** | `COUNT`, `COUNT(DISTINCT)` | How many staged rows and duplicate player IDs exist? | `id` | 1 row, 3 counts |
| **Q1.2** | `FILTER (WHERE ... LIKE / ~)` | How prevalent are mixed units, currency suffixes, star glyphs, and newlines? | `height`, `weight`, `market_value`, `weak_foot_stars`, `team_and_contract`, `loan_date_end` | 1 row, 9 diagnostic flags |
| **Q1.3** | `UNION ALL`, `COALESCE`, `TRIM` | What raw categorical values exist in foot and work-rate columns? | `preferred_foot`, `attack_work_rate`, `defense_work_rate` | Distinct raw values + counts |
| **Q2.1** | `CASE`, regex, `SPLIT_PART` | Preview imperial-to-metric conversion for height (`cm`) and weight (`kg`). | `height`, `weight` | 25 sample comparison rows |
| **Q2.2** | `CASE`, `~*`, `REGEXP_REPLACE` | Preview currency suffix parsing (`M`/`K`) into EUR integers. | `market_value`, `wage` | 25 sample comparison rows |
| **Q2.3** | `REGEXP_REPLACE`, `SPLIT_PART`, `TO_DATE` | Preview newline stripping, contract classification, and date parsing. | `team_and_contract`, `joined` | 25 sample comparison rows |
| **Q3.1** | `TRUNCATE`, `ROW_NUMBER()`, full `INSERT` | Deduplicate, clean all columns, and load `players_clean`. | All 28 target columns | Populated `players_clean` |
| **Q4.1** | `FILTER`, `MIN`/`MAX` | Verify post-clean row counts, NULL rates, and numeric bounds. | `height_cm`, `weight_kg`, `joined_date`, `market_value_eur` | 1 audit row |
| **Q4.2** | Regex & logic audit | Confirm zero residual newlines and check unknown contract types. | `club_name`, `contract_type`, `potential_rating`, `overall_rating` | 1 audit row |
| **Q4.3** | `ORDER BY ... DESC`, `LIMIT` | Spot-check the top 15 players by cleaned market value. | `player_name`, `club_name`, `market_value_eur`, `wage_eur` | Top 15 players |

### Key Design Choices

- **All-`TEXT` staging table (`fifa21_raw`):** Prevents `\copy` from failing midway on a single unexpected character; cleaning happens inside SQL where every transformation is inspectable.
- **Regex guard before every `TO_DATE` / numeric cast:** Prevents a single malformed string from aborting a 19K-row `INSERT`.
- **Strong `CHECK` constraints on `players_clean`:** Acts as a final automated safety gate (`height_cm BETWEEN 140 AND 220`, `overall_rating BETWEEN 1 AND 99`, `preferred_foot IN ('Left', 'Right')`).
- **Keeping `market_value_eur` as `BIGINT`:** Avoids 32-bit `INTEGER` overflow on high-value release clauses exceeding €2.14B (or large aggregate sums).

## 5. Complexity, Execution Cost & Assumptions

- **Profiling & Cleaning Pass (`O(n)`):** Single scan per preview query; full ETL in Q3.1 runs `ROW_NUMBER()` sort (`O(n log n)`) followed by linear regex transformations and bulk `INSERT`.
- **Assumptions & Pitfalls:**
  - `1 inch = 2.54 cm` and `1 lb = 0.453592 kg`; rounded values are stored as `SMALLINT`.
  - Currency values are converted using exact multipliers (`1,000,000` for `M`, `1,000` for `K`).
  - `fifa21 raw data v2.csv` column order/count should be confirmed before running `\copy` in case the Kaggle file version adds or reorders a column.

## 6. Experimental Results & Query Output Highlights

Executed on **PostgreSQL 19.0** (`mastering_sql_05`) — staging `\copy` of **18,979 raw rows** completed in **346.41 ms**, the full profiling, transformation, deduplication, `INSERT`, and audit pipeline completed in **1,681.27 ms** with **0 errors**. Full output logs live in [outputs/results.md](outputs/results.md) and [outputs/metrics.json](outputs/metrics.json).

### Before vs. After Remediation Summary

| Check | Raw Staging (`fifa21_raw`) | Cleaned (`players_clean`) |
| :--- | ---: | ---: |
| Total rows / distinct IDs | 18,979 / 18,979 (0 dups) | **18,979** |
| Mixed height / weight (`ft'in"` / `lbs`) | 40 players | **0** (`155–206 cm`, `50–110 kg`) |
| Embedded newlines in `club` | 18,742 rows | **0** |
| Star glyphs (`★`) in ratings | 18,979 rows | **0** (typed `SMALLINT` 1–5) |
| Currency strings (`M` / `K`) | 9,300 `M` · 9,431 `K` | **0** (typed EUR `BIGINT`/`INTEGER`) |
| Missing `height_cm`, `weight_kg`, `joined_date`, `market_value_eur` | — | **0 / 0 / 0 / 0** |
| Unknown contract types / `potential < overall` | — | **0 / 0** |

### Top Cleaned Market Valuations (Q4.3)

1. **K. Mbappé** (Paris Saint-Germain, `ST`, OVA `90`): `€185,500,000` · wage `€160,000`
2. **Neymar Jr** (Paris Saint-Germain, `LW`, OVA `91`): `€132,000,000` · wage `€270,000`
3. **K. De Bruyne** (Manchester City, `CAM`, OVA `91`): `€129,000,000` · wage `€370,000`

### Why Did X Happen?

- **Exact 77-column alignment:** Inspecting `fifa21 raw data v2.csv` confirmed `Club` and `Contract` are separate columns (unlike older scrapes combining them); updating `schema.sql` to `club` + `contract` loaded all 18,979 rows in 346 ms without a single parse error.
- **Zero post-clean anomalies:** Regex-guarded `CASE` conversions normalized 100% of mixed imperial/metric units (`40` players in `ft'in"` / `lbs`) and `18,742` newline-polluted club strings into strict `CHECK`-validated domains.

## 7. Optimization Tips, Pitfalls & Production Notes

- **Never clean raw CSVs destructively in place:** Always keep the raw staging table (`fifa21_raw`) immutable so cleaning rules can be re-run cleanly when bugs are discovered.
- **Beware silent `COALESCE` bias:** Replacing missing `market_value_eur` with `0` lowers average valuations artificially; prefer `NULL` for genuinely unknown measurements.
- **Watch `TRUNCATE` + `INSERT` transactions:** Wrap refreshes in `BEGIN; TRUNCATE ...; INSERT ...; COMMIT;` in production so readers never observe an empty table.
- **Next Steps:** Extract `clubs` and `nationalities` into normalized lookup tables and unpack the remaining 50 numeric attribute columns (`pac`, `sho`, `pas`, `dri`, `def`, `phy`) into `players_clean`.

## 8. Interview / Viva Q&A

- **Q: Why does `schema.sql` load `fifa21_raw` with every column typed as `TEXT`?**
  - *A:* Dirty values like `'€103.5M'`, `'6\'2"'`, and `'4 ★'` immediately fail strict `INTEGER` or `DATE` casts during `\copy`. Staging as `TEXT` isolates ingestion from transformation.
- **Q: Why does Q3.1 check `TRIM(joined) ~ '^[A-Za-z]{3} [0-9]{1,2}, [0-9]{4}$'` before calling `TO_DATE`?**
  - *A:* PostgreSQL raises a hard runtime error on invalid date strings. The regex guard routes malformed values safely to `NULL`.

### General Topic Interview Questions

- **Q: What is the difference between `COALESCE` and `NULLIF`?**
  - *A:* `COALESCE(a, b)` returns the first non-`NULL` argument (fallback); `NULLIF(a, b)` returns `NULL` when `a = b` (used for blank-to-NULL or divide-by-zero guards).

    ```sql
    SELECT COALESCE(NULLIF(TRIM(raw_col), ''), 'Unknown') AS clean_col FROM staging;
    ```

- **Q: Explain SQL three-valued logic.**
  - *A:* Expressions evaluate to `TRUE`, `FALSE`, or `UNKNOWN`. Any standard comparison with `NULL` (`= NULL`, `<> NULL`) produces `UNKNOWN`, which `WHERE` filters out.
- **Q: Why should you avoid `COALESCE(val, 0)` blindly on metrics?**
  - *A:* Imputing unknown measurements as `0` drags down `AVG()` and skews distributions; keep missing values as `NULL` unless zero is semantically accurate.
- **Q: How do you safely bucket timestamps by month in PostgreSQL?**
  - *A:* Use `DATE_TRUNC('month', ts)` instead of formatting to text (`TO_CHAR`), preserving native chronological sorting and range filtering.

    ```sql
    SELECT DATE_TRUNC('month', joined_date) AS month, COUNT(*) FROM players_clean GROUP BY 1 ORDER BY 1;
    ```

- **Q: How do you deduplicate rows cleanly while keeping the "best" record?**
  - *A:* Partition by the natural key using `ROW_NUMBER()` ordered by recency or completeness, and retain `WHERE rn = 1`.

## 9. Key Terms & Concepts

<table>
  <thead>
    <tr>
      <th>Concept</th>
      <th>Variant / Subtype</th>
      <th>Description</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td rowspan="3">NULL Handling</td>
      <td><code>COALESCE(a, b, ...)</code></td>
      <td>Returns the first non-<code>NULL</code> argument in the list.</td>
    </tr>
    <tr>
      <td><code>NULLIF(a, b)</code></td>
      <td>Converts a sentinel value (like <code>''</code> or <code>0</code>) to <code>NULL</code> when <code>a = b</code>.</td>
    </tr>
    <tr>
      <td>Three-Valued Logic</td>
      <td>Evaluates predicates as <code>TRUE</code>, <code>FALSE</code>, or <code>UNKNOWN</code> when <code>NULL</code> is involved.</td>
    </tr>
    <tr>
      <td rowspan="3">String &amp; Regex Cleaning</td>
      <td><code>TRIM</code> / <code>REGEXP_REPLACE</code></td>
      <td>Strips leading/trailing whitespace, embedded newlines, currency symbols, and glyphs.</td>
    </tr>
    <tr>
      <td><code>SPLIT_PART</code> / <code>SUBSTRING</code></td>
      <td>Extracts delimited tokens or regex capture groups cleanly in pure SQL.</td>
    </tr>
    <tr>
      <td><code>INITCAP</code></td>
      <td>Standardizes inconsistent casing (e.g., <code>'left'</code>, <code>'LEFT'</code> &rarr; <code>'Left'</code>).</td>
    </tr>
    <tr>
      <td rowspan="2">Date Functions</td>
      <td><code>TO_DATE(str, fmt)</code></td>
      <td>Parses formatted text dates into strongly typed PostgreSQL <code>DATE</code> values.</td>
    </tr>
    <tr>
      <td><code>DATE_TRUNC</code></td>
      <td>Truncates timestamps to a precision boundary (day, week, month, year) for rollups.</td>
    </tr>
    <tr>
      <td rowspan="2">Pipeline Safety</td>
      <td>All-<code>TEXT</code> Staging</td>
      <td>Permissive ELT landing table that isolates raw ingestion from transformation failures.</td>
    </tr>
    <tr>
      <td><code>CHECK</code> Constraints</td>
      <td>Declarative domain guards ensuring cleaned data stays within valid numeric/text bounds.</td>
    </tr>
  </tbody>
</table>

## 10. Setup & Execution

```bash
# 1. Download dataset into data/raw/
cd 05-Data-Cleaning
mkdir -p data/raw
kaggle datasets download -d yagunnersya/fifa-21-messy-raw-dataset-for-cleaning-exploring -p data/raw --unzip

# 2. Create database and load staging table
createdb mastering_sql_05
psql -d mastering_sql_05 -f schema.sql

# 3. Execute cleaning pipeline & post-clean audit
psql -d mastering_sql_05 -f queries.sql
```
