# 01 — Basics & Aggregations: NYC Short-Term Rental Market Explorer

Short-term rental platforms generate massive single-table listing inventories where hosts, pricing analysts, and policy researchers need fast, accurate market KPIs before moving to multi-table warehousing. This project analyzes **48,895 New York City Airbnb listings** (`AB_NYC_2019.csv`, 16 columns) in pure PostgreSQL using `SELECT`, `WHERE`, `GROUP BY`, `HAVING`, and conditional aggregations (`FILTER (WHERE ...)`). *(Placeholder: headline market insights and exact execution timings will be filled in after running `queries.sql`.)*

## 1. Dataset Card

- **Source:** [New York City Airbnb Open Data](https://www.kaggle.com/datasets/dgomonov/new-york-city-airbnb-open-data) (`dgomonov/new-york-city-airbnb-open-data`)
- **Engine:** PostgreSQL 14+
- **Table & Scale:**

| Table | Raw File | Approx. Rows | Columns | Primary Key |
| :--- | :--- | ---: | ---: | :--- |
| `nyc_listings` | `AB_NYC_2019.csv` | ~48,895 | 16 | `listing_id` |

- **Key Relationships:** Single denormalized analytical table (1 row = 1 listing snapshot). Hosts (`host_id`) appear repeatedly across multiple rows when they manage more than one property, enabling host-level rollups via `GROUP BY host_id`.
- **Real-World Data Quality Quirks:**
  - Unreviewed listings have `NULL` in both `last_review` and `reviews_per_month`.
  - A small number of `listing_name` and `host_name` entries are `NULL`.
  - Extreme outliers exist: `$0` nightly prices, `$10,000` luxury outliers, and `minimum_nights` exceeding 365 days.
  - Some listings report `availability_365 = 0` despite having historical reviews (deactivated or fully booked calendars).

## 2. Theoretical Foundations

### 2.0 Overview

Every relational analytical query builds on **SQL's declarative logical execution order**, which differs from the order in which clauses are written. In PostgreSQL, a query is logically evaluated as:

`FROM → JOIN → WHERE → GROUP BY → HAVING → SELECT → DISTINCT → ORDER BY → LIMIT / OFFSET`

Because `WHERE` runs before `GROUP BY`, row-level predicates cannot reference aggregate functions or `SELECT` column aliases. Conversely, `HAVING` runs after `GROUP BY`, making it the proper stage for filtering aggregated groups. PostgreSQL's planner may physically reorder operations when semantics remain identical (for example, pushing down selective predicates into an index scan), while preserving this exact logical meaning.

### 2.1 Projection & Deduplication (`SELECT`, `DISTINCT`, `ORDER BY`, `LIMIT`)

- **How it works:** `SELECT` evaluates expressions and column projections for surviving rows. `DISTINCT` removes duplicate output tuples via hashing or sorting. `ORDER BY` sorts the final result set, and `LIMIT`/`OFFSET` slices the ordered stream.
- **Advantages:** Simple, expressive, and minimizes network payload by transferring only required columns.
- **Disadvantages:** `SELECT *` wastes I/O and breaks downstream consumers when schemas evolve; `DISTINCT` and `ORDER BY` trigger sort or hash operators that spill to disk if `work_mem` is exceeded.
- **When to use:** Exploratory sampling, reporting tables, and top-N leaderboards (`ORDER BY ... LIMIT`).

### 2.2 Row-Level Filtering (`WHERE`, `BETWEEN`, `IN`, `ILIKE`, `IS NULL`)

- **How it works:** Evaluates boolean predicates row-by-row immediately after `FROM`. PostgreSQL implements SQL's three-valued logic (`TRUE`, `FALSE`, `UNKNOWN`): any predicate involving `NULL` with `=`, `<>`, or `<` evaluates to `UNKNOWN`, which `WHERE` discards. `ILIKE` performs case-insensitive pattern matching; `BETWEEN a AND b` is inclusive (`>= a AND <= b`).
- **Advantages:** Reduces the row count early before expensive grouping, sorting, or joining.
- **Disadvantages:** Leading-wildcard patterns (`ILIKE '%loft%'`) prevent standard B-Tree index use and force sequential scans unless backed by a `GIN` trigram index (`pg_trgm`).
- **When to use:** Always filter as early and selectively as possible on non-aggregated attributes.

### 2.3 Grouping & Aggregate Functions (`GROUP BY`, `COUNT`, `SUM`, `AVG`, `PERCENTILE_CONT`)

- **How it works:** `GROUP BY` partitions rows sharing identical grouping-key values into buckets and computes one summary row per bucket. `COUNT(*)` counts all rows in a bucket including `NULL`s; `COUNT(col)` ignores `NULL`s in `col`. Ordered-set aggregates like `PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY price)` sort values within each group to compute exact continuous medians and quantiles.
- **Advantages:** Turns tens of thousands of raw observations into concise business metrics in a single pass (via HashAggregate or GroupAggregate).
- **Disadvantages:** Every non-aggregated column in `SELECT` must appear in `GROUP BY` (functional dependency exception aside). `AVG(price)` is sensitive to extreme outliers — pair it with median (`PERCENTILE_CONT`).
- **When to use:** KPI dashboards, category summaries, and distribution checks.

### 2.4 Post-Aggregation Filtering (`HAVING` vs. `WHERE`)

- **How it works:** `HAVING` evaluates predicates against the collapsed group rows emitted by `GROUP BY`, allowing filters on aggregates such as `COUNT(*) >= 200 AND AVG(price) > 150`.
- **Advantages:** Expresses group-level thresholds cleanly without needing a wrapping subquery.
- **Disadvantages:** Putting row-level filters (e.g., `neighbourhood_group = 'Manhattan'`) inside `HAVING` wastes work because PostgreSQL may group discarded rows first (though the planner tries to push safe predicates down).
- **When to use:** Use `WHERE` for individual row predicates and `HAVING` strictly for aggregate predicates.

### 2.5 Conditional Aggregation (`FILTER (WHERE ...)`)

- **How it works:** PostgreSQL supports the SQL-standard `agg(x) FILTER (WHERE condition)` clause, which restricts which rows enter an individual aggregate without affecting other aggregates in the same `SELECT`.
- **Advantages:** Cleaner, more readable, and often faster than multiple `CASE WHEN` sums or separate self-joins; computes multi-tier buckets in one table scan.
- **Disadvantages:** PostgreSQL-standard syntax (`FILTER`) is not supported in older MySQL versions (which require `SUM(CASE WHEN ... THEN 1 ELSE 0 END)`).
- **When to use:** Side-by-side price bands, status counts, and NULL audits in a single pass.

### 2.6 Related Syllabus Concepts (`UNION` vs. `UNION ALL`)

- `UNION` combines two compatible result sets and **deduplicates** them (requires a sort or hash unique step).
- `UNION ALL` concatenates both result sets **without deduplicating**, running strictly faster when duplicates are impossible or acceptable.

## 3. Schema / Query Pipeline Architecture

```mermaid
flowchart LR
    A["AB_NYC_2019.csv (48,895 rows)"] --> B["psql \\copy loader"]
    B --> C["nyc_listings (PostgreSQL Table)"]
    C --> D["Section 1: Profiling & NULL Audit"]
    D --> E["Section 2-3: SELECT, DISTINCT, WHERE"]
    E --> F["Section 4-5: GROUP BY & HAVING Rollups"]
    F --> G["Section 6-7: FILTER Buckets & Edge-Case Audits"]
```

## 4. Inputs & Outputs

| Query | SQL Technique(s) | Business Question | Key Columns Used | Expected Output Shape |
| :--- | :--- | :--- | :--- | :--- |
| **Q1.1** | `COUNT(*)`, `COUNT(DISTINCT ...)`, `MIN`, `MAX` | How many listings, hosts, boroughs, neighbourhoods, and room types exist? | `host_id`, `neighbourhood_group`, `neighbourhood`, `room_type`, `last_review` | 1 summary row, 7 metrics |
| **Q1.2** | `COUNT(*) FILTER (WHERE col IS NULL)` | Which columns contain `NULL` values and how many rows are affected? | `listing_name`, `host_name`, `last_review`, `reviews_per_month` | 1 row, 4 NULL counts |
| **Q1.3** | `MIN`, `AVG`, `PERCENTILE_CONT`, `MAX` | What is the overall nightly price distribution? | `price` | 1 row, 5 distribution stats |
| **Q2.1** | `SELECT DISTINCT`, `ORDER BY` | What borough and room-type combinations exist? | `neighbourhood_group`, `room_type` | ~15 unique pairs |
| **Q2.2** | `ORDER BY ... DESC`, `LIMIT` | Which 15 listings have the highest nightly price? | `listing_id`, `listing_name`, `neighbourhood_group`, `price`, `number_of_reviews` | Top 15 rows |
| **Q3.1** | `WHERE`, `BETWEEN`, `<=`, `>` | Which Manhattan entire homes ($150–$300, ≤3 min nights, >180 days) are top-reviewed? | `neighbourhood_group`, `room_type`, `price`, `minimum_nights`, `availability_365` | Up to 25 rows |
| **Q3.2** | `WHERE`, `IN`, `ILIKE`, `OR` | Which Brooklyn/Queens loft or studio listings have ≥100 reviews? | `neighbourhood_group`, `listing_name`, `number_of_reviews` | Filtered loft/studio rows |
| **Q3.3** | `WHERE ... IS NULL`, `GROUP BY` | How many unreviewed listings exist per borough? | `neighbourhood_group`, `last_review` | 5 borough rows |
| **Q4.1** | Multi-metric `GROUP BY`, `SUM`, `AVG`, `PERCENTILE_CONT` | How do supply, pricing, and reviews compare across all five boroughs? | `neighbourhood_group`, `price`, `number_of_reviews`, `availability_365` | 5 rows |
| **Q4.2** | Multi-column `GROUP BY` | What is the supply and pricing breakdown by borough and room type? | `neighbourhood_group`, `room_type`, `price`, `minimum_nights`, `reviews_per_month` | ~15 rows |
| **Q5.1** | `GROUP BY`, `HAVING` | Which neighbourhoods have ≥200 listings and avg price >$150? | `neighbourhood_group`, `neighbourhood`, `price` | Qualifying neighbourhoods |
| **Q5.2** | `WHERE` + `GROUP BY` + `HAVING` | Which multi-property hosts manage ≥10 listings with >1 avg review/month? | `host_id`, `host_name`, `price`, `number_of_reviews`, `reviews_per_month` | Qualifying hosts |
| **Q6.1** | `FILTER (WHERE ...)`, `NULLIF` | What share of each borough's listings are budget, mid-range, or luxury? | `neighbourhood_group`, `price` | 5 rows with % share |
| **Q7.1** | `FILTER (WHERE ...)` anomaly audit | How many listings have $0 price, extreme prices, >365 min nights, or date conflicts? | `price`, `minimum_nights`, `availability_365`, `number_of_reviews`, `last_review` | 1 audit row, 5 flags |
| **Q7.2** | `WHERE price = 0`, `ORDER BY` | Which specific listings are priced at $0 for manual review? | `listing_id`, `listing_name`, `host_id`, `neighbourhood_group`, `price` | Anomalous $0 rows |

### Key Design Choices

- **`FILTER (WHERE ...)` over `CASE WHEN`:** Expresses conditional counts directly in ANSI/PostgreSQL syntax without boilerplate `THEN 1 ELSE 0 END` expressions.
- **`NULLIF(COUNT(*), 0)` in Q6.1:** Guards division-by-zero even if an upstream filter ever returns zero rows.
- **`PERCENTILE_CONT(0.50)` alongside `AVG()`:** Real-estate and Airbnb prices are heavily right-skewed; showing both mean and median prevents luxury outliers from distorting business takeaways.
- **Explicit `CHECK` constraints in `schema.sql`:** Validates `price >= 0`, `minimum_nights >= 1`, `number_of_reviews >= 0`, and `availability_365 BETWEEN 0 AND 365` directly at load time.

## 5. Complexity, Execution Cost & Assumptions

- **Table Scans (`O(n)`):** Because queries aggregate across all ~48.9K listings with no secondary indexes, PostgreSQL executes sequential scans (`Seq Scan`) at `O(n)` cost — typically milliseconds on a 7 MB table.
- **HashAggregate vs. GroupAggregate:** For low-cardinality groupings (5 boroughs, 3 room types), PostgreSQL chooses `HashAggregate` (`O(n)` time, `O(g)` memory where `g` is group count). When an ordered-set aggregate (`PERCENTILE_CONT`) is requested, PostgreSQL sorts each group (`O(n log n)`).
- **Assumptions & Pitfalls:**
  - `COUNT(*)` counts every row; `AVG(reviews_per_month)` silently ignores `NULL` rows, so average reviews per month reflects *reviewed* listings only.
  - `neighbourhood_group` names are assumed consistently cased (`'Manhattan'`, `'Brooklyn'`, etc.).
  - `calculated_host_listings_count` is a pre-computed snapshot value from the source CSV and may differ slightly from `COUNT(*)` if any rows were dropped.

## 6. Experimental Results & Query Output Highlights

Executed on **PostgreSQL 19.0** (`mastering_sql_01`) — schema load & `\copy` of **48,895 rows** completed in **1,152.54 ms**, all 15 queries completed in **1,259.21 ms** with **0 errors**. Full output logs live in [outputs/results.md](outputs/results.md) and [outputs/metrics.json](outputs/metrics.json).

### Key Summary Metrics

- **Catalog span (Q1.1):** 48,895 listings · 37,457 distinct hosts · 5 boroughs · 221 neighbourhoods · 3 room types (`2011-03-28` to `2019-07-08`)
- **NULL audit (Q1.2):** `0` missing listing names · `21` missing host names · `10,052` missing `last_review` & `reviews_per_month` (20.6% unreviewed)
- **Price distribution (Q1.3):** min `$0` · mean `$152.72` · median `$106` · p95 `$355` · max `$10,000`
- **Anomaly audit (Q7.1):** `11` `$0`-price listings · `298` extreme listings (`≥ $1,000`) · `14` over-year min stays (`> 365`) · `12,688` unavailable-but-reviewed listings · `0` zero-review rows with a review date

### Borough Pricing & Luxury Share (Q4.1 + Q6.1)

| Borough | Listings | Avg Price | Median Price | Total Reviews | Luxury (`≥$250`) Share |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Manhattan | 21,661 | $196.88 | $150 | 454,569 | 20.27% |
| Brooklyn | 20,104 | $124.38 | $90 | 486,574 | 7.58% |
| Queens | 5,666 | $99.52 | $75 | 156,950 | 4.47% |
| Bronx | 1,091 | $87.50 | $65 | 28,371 | 3.57% |
| Staten Island | 373 | $114.81 | $75 | 11,541 | 5.36% |

### Why Did X Happen?

- **Mean vs. median gap:** Manhattan's mean (`$196.88`) sits 31% above its median (`$150`) because 298 extreme luxury listings (`≥ $1,000`, peaking at `$10,000`) pull the arithmetic average upward.
- **Unreviewed parity:** Exactly `10,052` listings have `NULL` in both `last_review` and `reviews_per_month`, confirming consistent upstream generation when `number_of_reviews = 0`.
- **Top professional host:** `Sonder (NYC)` manages `327` listings averaging `$253.20`/night, accounting for nearly 10× the inventory of the next-largest host (`Melissa`, 34 listings).

## 7. Optimization Tips, Pitfalls & Production Notes

- **Avoid `SELECT *` in production:** Explicit column lists protect downstream ETL pipelines and allow PostgreSQL Index-Only Scans later.
- **Leading wildcard trap:** `listing_name ILIKE '%loft%'` cannot use a standard B-Tree index; at multi-million-row scale, enable `pg_trgm` and add a `GIN` index (`gin_trgm_ops`).
- **`NULL` in `COUNT` vs. `AVG`:** Always document whether denominator metrics include unreviewed (`NULL`) listings or use `COALESCE(reviews_per_month, 0)`.
- **Filter before grouping:** Move non-aggregate conditions into `WHERE` instead of `HAVING` so fewer tuples enter hash/sort buckets.
- **Next Steps:** Normalize `hosts` and `neighbourhoods` into separate tables, add `pg_trgm` for text search, or partition historical monthly snapshots by `snapshot_date`.

## 8. Interview / Viva Q&A

- **Q: Why did Q1.3 compute both `AVG(price)` and `PERCENTILE_CONT(0.50)`?**
  - *A:* Airbnb nightly prices are right-skewed with extreme outliers ($10,000/night). The mean is pulled upward, whereas the median represents a typical guest listing.
- **Q: In Q5.2, why are `host_name IS NOT NULL` and `COUNT(*) >= 10` in different clauses?**
  - *A:* `host_name IS NOT NULL` filters individual rows before grouping (`WHERE`); `COUNT(*) >= 10` filters aggregated host groups (`HAVING`).

### General Topic Interview Questions

- **Q: What is the logical execution order of a SQL query in PostgreSQL?**
  - *A:* `FROM` → `JOIN` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `DISTINCT` → `ORDER BY` → `LIMIT`/`OFFSET`. That is why `WHERE` cannot reference `SELECT` aliases or aggregates.
- **Q: What is the difference between `WHERE` and `HAVING`?**
  - *A:* `WHERE` filters individual rows before grouping; `HAVING` filters collapsed group rows after `GROUP BY`.

    ```sql
    SELECT neighbourhood, COUNT(*) FROM nyc_listings WHERE price > 0 GROUP BY neighbourhood HAVING COUNT(*) >= 200;
    ```

- **Q: What is the difference between `COUNT(*)` and `COUNT(column)`?**
  - *A:* `COUNT(*)` counts every row in the group including `NULL`s; `COUNT(column)` counts only rows where `column IS NOT NULL`.

    ```sql
    SELECT COUNT(*) AS all_rows, COUNT(last_review) AS reviewed_rows FROM nyc_listings;
    ```

- **Q: How do you find duplicate rows in a table using `GROUP BY`?**
  - *A:* Group by the candidate key columns and filter `HAVING COUNT(*) > 1`.

    ```sql
    SELECT host_id, listing_name, COUNT(*) FROM nyc_listings GROUP BY host_id, listing_name HAVING COUNT(*) > 1;
    ```

- **Q: When is `UNION ALL` preferred over `UNION`?**
  - *A:* Always prefer `UNION ALL` when duplicates do not need removal — it skips the sort/hash deduplication step and runs significantly faster.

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
      <td rowspan="2">Row vs. Group Filtering</td>
      <td><code>WHERE</code></td>
      <td>Filters individual rows before <code>GROUP BY</code>; cannot reference aggregates or <code>SELECT</code> aliases.</td>
    </tr>
    <tr>
      <td><code>HAVING</code></td>
      <td>Filters collapsed group rows after <code>GROUP BY</code>; used for aggregate thresholds like <code>COUNT(*) &gt;= 200</code>.</td>
    </tr>
    <tr>
      <td rowspan="2">Counting Semantics</td>
      <td><code>COUNT(*)</code></td>
      <td>Counts all tuples in a group, including rows containing <code>NULL</code> values.</td>
    </tr>
    <tr>
      <td><code>COUNT(col)</code></td>
      <td>Counts only tuples where <code>col IS NOT NULL</code>; ignores missing values.</td>
    </tr>
    <tr>
      <td rowspan="2">Conditional Aggregation</td>
      <td><code>FILTER (WHERE ...)</code></td>
      <td>PostgreSQL/SQL-standard syntax scoping a predicate to a single aggregate expression.</td>
    </tr>
    <tr>
      <td><code>CASE WHEN</code> inside aggregate</td>
      <td>Portable alternative across dialects without <code>FILTER</code> support (e.g., older MySQL).</td>
    </tr>
    <tr>
      <td rowspan="2">Set Concatenation</td>
      <td><code>UNION</code></td>
      <td>Combines two compatible result sets and removes duplicate rows via sort or hash.</td>
    </tr>
    <tr>
      <td><code>UNION ALL</code></td>
      <td>Appends both result sets directly without deduplication; faster when duplicates are safe.</td>
    </tr>
    <tr>
      <td rowspan="2">Three-Valued Logic</td>
      <td><code>IS NULL</code> / <code>IS NOT NULL</code></td>
      <td>Required predicates for testing missingness; avoids <code>UNKNOWN</code> comparisons.</td>
    </tr>
    <tr>
      <td><code>NULLIF(a, b)</code></td>
      <td>Returns <code>NULL</code> when <code>a = b</code>; commonly used to prevent division-by-zero errors.</td>
    </tr>
  </tbody>
</table>

## 10. Setup & Execution

```bash
# 1. Download dataset into data/raw/
cd 01-Basics-and-Aggregations
mkdir -p data/raw
kaggle datasets download -d dgomonov/new-york-city-airbnb-open-data -p data/raw --unzip

# 2. Create database and load schema + CSV
createdb mastering_sql_01
psql -d mastering_sql_01 -f schema.sql

# 3. Run all analytical queries
psql -d mastering_sql_01 -f queries.sql
```
