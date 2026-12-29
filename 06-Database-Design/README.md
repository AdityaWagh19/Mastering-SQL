# 06 — Database Design: Movie Studio 3NF Schema & Constraints Lab

Poorly designed schemas cram repeating groups and JSON blobs into wide flat tables, causing update anomalies, duplicate facts, and broken integrity. This project transforms the **TMDB 5000 Movie Dataset** (**~4,803 movies, 2 raw CSVs packed with JSON arrays**) progressively across four PostgreSQL schemas — **`unf` → `nf1` → `nf2` → `nf3`** — ending in a production-grade 3NF/BCNF relational model enforced by `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, and `CHECK` constraints plus rolled-back integrity tests. *(Placeholder: exact normalized entity counts and revenue reconciliation totals will be filled in after running `queries.sql`.)*

## 1. Dataset Card

- **Source:** [TMDB 5000 Movie Dataset](https://www.kaggle.com/datasets/tmdb/tmdb-movie-metadata) (`tmdb/tmdb-movie-metadata`)
- **Engine:** PostgreSQL 14+
- **Raw Staging Tables (`unf` schema):**

| Table | Raw File | Approx. Rows | File Size | Notable Nested JSONB Arrays |
| :--- | :--- | ---: | ---: | :--- |
| `unf.raw_movies` | `tmdb_5000_movies.csv` | ~4,803 | ~5.7 MB | `genres`, `keywords`, `production_companies`, `production_countries`, `spoken_languages` |
| `unf.raw_credits` | `tmdb_5000_credits.csv` | ~4,803 | ~40.0 MB | `cast_json`, `crew_json` |

- **Normalized Target Schema (`nf3`):** 7 entity/lookup tables (`movies`, `people`, `genres`, `keywords`, `companies`, `countries`, `languages`, plus `release_statuses`) and 7 M:N junction tables (`movie_genres`, `movie_keywords`, `movie_companies`, `movie_countries`, `movie_spoken_languages`, `movie_cast`, `movie_crew`).
- **Real-World Data Quality Quirks:**
  - Empty JSON arrays (`[]`) for movies lacking genres, keywords, or companies.
  - Missing `release_date` or `runtime` values.
  - People appearing in *both* `cast` and `crew` arrays (e.g., actor-directors) requiring a single unified `nf3.people` table.

## 2. Theoretical Foundations

### 2.0 Overview

**Normalization** systematically decomposes relations using **functional dependencies** (`X → Y`, meaning `X` uniquely determines `Y`) to eliminate redundancy and prevent *insertion*, *update*, and *deletion anomalies*. Normalized schemas excel in **OLTP** transactional workloads where write integrity matters most, whereas denormalized **Star Schemas** are intentionally used in **OLAP** analytics warehouses to minimize join depth for read-heavy BI queries.

### 2.1 Progressive Normal Forms (UNF → 1NF → 2NF → 3NF → BCNF)

- **UNF (Unnormalized Form):** Contains repeating groups or nested JSON arrays inside single cells (`genres = '[{"id": 28, "name": "Action"}]'`).
- **1NF (First Normal Form):** Every cell holds a single atomic value — JSON arrays are exploded into separate rows (`nf1.movie_genres_flat`, `nf1.movie_cast_flat`). *Flaw:* Partial dependencies remain on composite PKs (`movie_title` repeats for every genre row).
- **2NF (Second Normal Form):** In 1NF, and every non-key attribute depends on the **whole** primary key (`nf2.movies_base`, `nf2.genres`, `nf2.movie_genres`). *Flaw:* Transitive dependencies remain (`status_name` repeated as text in `movies_base`).
- **3NF / BCNF (Third / Boyce-Codd Normal Form):** Every non-key attribute depends solely on the key, the whole key, and nothing but the key (`X → Y` implies `X` is a superkey in BCNF). Eliminates update anomalies across all entities and lookup tables.

### 2.2 Keys & Declarative Constraints

- **Surrogate vs. Natural Keys:** Natural keys carry business meaning (`iso_639_1`, `iso_3166_1`); surrogate keys (`status_id SMALLSERIAL`) are compact, immutable, and decouple relationships from changing labels.
- **Declarative Constraints:**
  - `PRIMARY KEY`: Enforces uniqueness + `NOT NULL` + creates a unique B-Tree index.
  - `FOREIGN KEY`: Enforces referential integrity (with `ON DELETE CASCADE` on M:N junctions).
  - `UNIQUE`: Prevents duplicate natural labels (`genres.genre_name`).
  - `NOT NULL`: Guarantees mandatory columns never hold missing values.
  - `CHECK`: Enforces domain rules directly inside PostgreSQL (`vote_average BETWEEN 0 AND 10`, `budget_usd >= 0`).

### 2.3 Related Syllabus Concepts: ACID, Isolation Levels & MVCC

- **ACID:** Atomicity (all-or-nothing transactions like `BEGIN; ... ROLLBACK;`), Consistency (all constraints satisfied), Isolation (concurrent transactions don't corrupt state), Durability (WAL persists committed writes).
- **PostgreSQL Isolation Levels:** `READ COMMITTED` (default), `REPEATABLE READ` (snapshot isolation), `SERIALIZABLE` (full SSI conflict detection). Note: PostgreSQL prevents dirty reads even at `READ UNCOMMITTED`.
- **MVCC (Multi-Version Concurrency Control):** Writers append new row versions instead of overwriting in place, so readers never block writers and writers never block readers; `VACUUM` later reclaims dead tuples.

## 3. Schema / Query Pipeline Architecture

```mermaid
erDiagram
    release_statuses ||--o{ movies : classifies
    languages ||--o{ movies : original_language
    movies ||--o{ movie_genres : tagged
    genres ||--o{ movie_genres : defines
    movies ||--o{ movie_keywords : tagged
    keywords ||--o{ movie_keywords : defines
    movies ||--o{ movie_companies : produced_by
    companies ||--o{ movie_companies : produces
    movies ||--o{ movie_countries : filmed_in
    countries ||--o{ movie_countries : hosts
    movies ||--o{ movie_spoken_languages : speaks
    languages ||--o{ movie_spoken_languages : used_in
    movies ||--o{ movie_cast : casts
    people ||--o{ movie_cast : acts_as
    movies ||--o{ movie_crew : employs
    people ||--o{ movie_crew : works_as
```

## 4. Inputs & Outputs

| Step / Query | SQL Technique(s) | Purpose / Business Question | Target Schema / Tables | Expected Output Shape |
| :--- | :--- | :--- | :--- | :--- |
| **DDL Stage 0** | `CREATE SCHEMA unf`, `JSONB`, `\copy` | Stage raw CSVs with embedded JSON arrays safely. | `unf.raw_movies`, `unf.raw_credits` | 2 staged tables |
| **DDL Stage 1** | `CREATE SCHEMA nf1` | Demonstrate atomic row explosion (1NF). | `nf1.movie_genres_flat`, `nf1.movie_cast_flat` | 2 DDL tables |
| **DDL Stage 2** | `CREATE SCHEMA nf2` | Demonstrate partial-dependency removal (2NF). | `nf2.movies_base`, `nf2.genres`, `nf2.movie_genres` | 3 DDL tables |
| **DDL Stage 3** | `CREATE SCHEMA nf3`, PK/FK/UNIQUE/CHECK | Full 3NF/BCNF relational movie studio schema. | 8 entity + 7 junction tables | 15 constrained tables |
| **Q1.1** | `jsonb_array_length`, scalar subqueries | Profile raw counts, duplicates, and empty JSON arrays. | `unf.raw_movies`, `unf.raw_credits` | 1 profile row |
| **Q2.1–Q2.5** | `LATERAL jsonb_array_elements`, `ON CONFLICT` | Populate normalized lookups, unified `people`, and `movies`. | `nf3.*` entities | Populated dimension & fact tables |
| **Q3.1–Q3.2** | `LATERAL jsonb_array_elements`, `DISTINCT` | Populate all 7 M:N junction tables (`movie_genres`, `movie_cast`, etc.). | `nf3.movie_*` junctions | Populated M:N edges |
| **Q4.1** | `BEGIN; INSERT; SELECT; ROLLBACK;` | Verify a valid movie insert succeeds and leaves DB clean. | `nf3.movies` | 1 transient row (rolled back) |
| **Q4.2** | Commented negative tests | Verify `CHECK`, `FOREIGN KEY`, and `UNIQUE` reject bad writes. | `nf3.movies`, `nf3.genres` | Constraint errors on uncomment |
| **Q5.1** | Cross-schema reconciliation | Confirm zero data loss (`COUNT`, `SUM(budget)`, `SUM(revenue)`) UNF vs. 3NF. | `unf.raw_movies` vs. `nf3.movies` | 1 audit row |
| **Q5.2** | 3-table join, `GROUP BY`, `HAVING` | Top 15 directors by cumulative revenue (≥5 films). | `nf3.movie_crew`, `nf3.people`, `nf3.movies` | Top 15 directors |

### Key Design Choices

- **Unified `nf3.people` table:** Prevents duplicating individuals who act in one film and direct another; role distinction lives on `movie_cast` vs. `movie_crew`.
- **`ON DELETE CASCADE` on M:N junctions:** Deleting a movie automatically cleans its bridge rows without leaving orphan records.
- **`ON CONFLICT DO NOTHING` on lookup loads:** Makes JSONB unpacking idempotent when re-running ETL queries.
- **`BEGIN; ... ROLLBACK;` integrity test:** Demonstrates transactional safety without polluting production rows.

## 5. Complexity, Execution Cost & Assumptions

- **JSONB Unpacking (`O(n × k)`):** `LATERAL jsonb_array_elements()` emits `k` rows per movie array — negligible on 4,803 movies (~100K+ total cast/crew rows).
- **Write Overhead:** Every `PRIMARY KEY` and `UNIQUE` constraint maintains a B-Tree index (`O(log n)` per insert); `FOREIGN KEY` checks probe the parent PK index.
- **Assumptions & Pitfalls:**
  - `tmdb_5000_movies.csv` and `tmdb_5000_credits.csv` both contain valid JSON arrays in their nested columns.
  - `credit_id` uniquely identifies each cast/crew appearance in TMDB.

## 6. Experimental Results & Query Output Highlights

Executed on **PostgreSQL 19.0** (`mastering_sql_06`) — progressive schema creation + JSONB staging `\copy` (`4,803` movies, `4,803` credits) completed in **5,200.46 ms**; full 3NF ETL unpacking, M:N junction population, rolled-back integrity test, and reconciliation audit completed in **26,837.49 ms** with **0 errors**. Full output logs live in [outputs/results.md](outputs/results.md) and [outputs/metrics.json](outputs/metrics.json).

### Lossless UNF → 3NF Reconciliation (Q5.1)

| Metric | `unf.raw_movies` | `nf3.movies` | Variance |
| :--- | ---: | ---: | ---: |
| Movie count | `4,803` | `4,803` | **0** |
| Total budget (USD) | `$139,503,326,521` | `$139,503,326,521` | **$0** |
| Total revenue (USD) | `$395,097,847,444` | `$395,097,847,444` | **$0** |

### Top Directors in Normalized 3NF Schema (Q5.2, ≥5 Films)

1. **Steven Spielberg** — `27` films · `$9,147,393,164` · avg vote `6.97`
2. **Peter Jackson** — `9` films · `$6,498,642,820` · avg vote `7.33`
3. **James Cameron** — `7` films · `$5,883,569,439` · avg vote `7.33`
4. **Michael Bay** — `12` films · `$5,832,524,638` · avg vote `6.40`
5. **Christopher Nolan** — `8` films · `$4,227,483,234` · avg vote `7.80` *(highest rating in top 15)*

### Why Did X Happen?

- **Exact zero-variance reconciliation:** `LATERAL jsonb_array_elements()` unpacked every nested JSON array into normalized 3NF tables while preserving exact movie counts, budgets, and box-office revenues to the penny.
- **Transactional test safety:** Q4.1 inserted synthetic `movie_id = 9999999`, verified it inside the open transaction, and executed `ROLLBACK` — leaving `nf3.movies` at exactly `4,803` rows.

## 7. Optimization Tips, Pitfalls & Production Notes

- **Don't stop at 3NF blindly for analytics:** For BI dashboards scanning millions of rows across 7 joins, expose a materialized **Star Schema** view/table layer downstream.
- **Index foreign keys on large junction tables:** Add indexes on `movie_cast (movie_id)` and `movie_crew (person_id, job_title)` as row counts scale.
- **Keep integrity in the database, not just the app:** Application validations get bypassed by ad-hoc scripts and batch imports; PostgreSQL `CHECK`/`FK` constraints protect every writer.
- **Next Steps:** Add a `movie_ratings_history` table and a materialized OLAP summary view (`mv_director_box_office`).

## 8. Interview / Viva Q&A

- **Q: Why does Q2.4 merge `cast_json` and `crew_json` into a single `nf3.people` table?**
  - *A:* People can both act and direct (e.g., Clint Eastwood, Ben Affleck). Storing them in one entity table prevents update anomalies if a person's name changes.
- **Q: What is the difference between `nf1`, `nf2`, and `nf3` in `schema.sql`?**
  - *A:* `nf1` removes nested JSON arrays into atomic rows; `nf2` separates attributes that depended on only part of a composite key; `nf3` extracts remaining lookup entities (`release_statuses`, `languages`, `countries`) to eliminate transitive dependencies.

### General Topic Interview Questions

- **Q: Explain 1NF, 2NF, and 3NF in one sentence each.**
  - *A:* 1NF = atomic values only (no repeating groups); 2NF = no partial dependency on part of a composite PK; 3NF = no transitive dependency between non-key columns.
- **Q: What is the difference between OLTP and OLAP database design?**
  - *A:* OLTP (normalized 3NF) optimizes fast, anomaly-free concurrent writes; OLAP (denormalized Star/Snowflake Schema) optimizes read-heavy analytical aggregations with fewer joins.
- **Q: How does PostgreSQL guarantee each ACID property?**
  - *A:* Atomicity via transaction status/rollback; Consistency via constraints (`PK`, `FK`, `CHECK`, `UNIQUE`); Isolation via MVCC & isolation levels; Durability via WAL (Write-Ahead Logging).
- **Q: How does PostgreSQL MVCC handle concurrent reads and writes?**
  - *A:* Updates/deletes create new row versions (`xmin`/`xmax`) rather than overwriting in place, so readers never block writers and writers never block readers; `VACUUM` later reclaims dead tuples.
- **Q: When should you choose a surrogate key over a natural key?**
  - *A:* Prefer surrogate keys (`GENERATED ALWAYS AS IDENTITY` / `SERIAL`) when natural keys are wide, composite, nullable, or prone to business changes (e.g., emails or names).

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
      <td rowspan="4">Normal Forms</td>
      <td>1NF</td>
      <td>Atomic values only; no nested arrays or repeating groups inside cells.</td>
    </tr>
    <tr>
      <td>2NF</td>
      <td>1NF with no partial dependencies on a subset of a composite primary key.</td>
    </tr>
    <tr>
      <td>3NF</td>
      <td>2NF with no transitive dependencies between non-key attributes.</td>
    </tr>
    <tr>
      <td>BCNF</td>
      <td>Stricter 3NF: for every functional dependency <code>X &rarr; Y</code>, <code>X</code> is a superkey.</td>
    </tr>
    <tr>
      <td rowspan="2">Key Types</td>
      <td>Natural Key</td>
      <td>Business-meaningful identifier (e.g., ISO country code <code>'US'</code>).</td>
    </tr>
    <tr>
      <td>Surrogate Key</td>
      <td>Synthetic, immutable identifier (e.g., <code>SERIAL</code> / identity integer).</td>
    </tr>
    <tr>
      <td rowspan="2">Architecture Models</td>
      <td>OLTP (3NF)</td>
      <td>Write-optimized normalized schema enforcing strict transactional integrity.</td>
    </tr>
    <tr>
      <td>OLAP (Star Schema)</td>
      <td>Read-optimized fact + dimension schema reducing join depth for BI queries.</td>
    </tr>
    <tr>
      <td rowspan="3">Concurrency &amp; Transactions</td>
      <td>ACID</td>
      <td>Atomicity, Consistency, Isolation, and Durability guarantees for database transactions.</td>
    </tr>
    <tr>
      <td>MVCC</td>
      <td>Multi-Version Concurrency Control allowing non-blocking concurrent reads and writes.</td>
    </tr>
    <tr>
      <td>Isolation Levels</td>
      <td><code>READ COMMITTED</code> (default), <code>REPEATABLE READ</code>, and <code>SERIALIZABLE</code>.</td>
    </tr>
  </tbody>
</table>

## 10. Setup & Execution

```bash
# 1. Download dataset into data/raw/
cd 06-Database-Design
mkdir -p data/raw
kaggle datasets download -d tmdb/tmdb-movie-metadata -p data/raw --unzip

# 2. Create database, progressive schemas, and load UNF staging tables
createdb mastering_sql_06
psql -d mastering_sql_06 -f schema.sql

# 3. Populate 3NF schema, run integrity tests & reconciliation
psql -d mastering_sql_06 -f queries.sql
```
