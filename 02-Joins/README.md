# 02-Joins

## Project Overview

**E-Commerce Fulfillment & Seller Network Analysis** — a self-contained PostgreSQL project practicing every relational join pattern (`INNER`, `LEFT`, `RIGHT`, `FULL OUTER`, `CROSS`, and `SELF JOIN`) on real Brazilian marketplace data.

## Dataset

- **Source:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (`olistbr/brazilian-ecommerce`)
- **Scale:** ~100K orders across 9 CSV files (~44.7 MB compressed)
- **Download via Kaggle CLI:**

```bash
mkdir -p data/raw
kaggle datasets download -d olistbr/brazilian-ecommerce -p data/raw --unzip
```

## Files

| File | Description |
| :--- | :--- |
| `schema.sql` | PostgreSQL DDL for all 9 Olist tables with PKs, FKs, and `\copy` loaders from `data/raw/`. |
| `queries.sql` | Numbered PostgreSQL queries covering EDA, `INNER`, `LEFT`, `RIGHT`, `FULL OUTER`, `SELF`, multi-table joins, and referential audit checks. |

## How to Run

```bash
createdb mastering_sql_02
psql -d mastering_sql_02 -f schema.sql
psql -d mastering_sql_02 -f queries.sql
```

## Topics Covered

- `INNER JOIN` multi-table fulfillment pipelines
- `LEFT JOIN` & anti-joins (`WHERE right.key IS NULL`)
- `RIGHT JOIN` coverage comparisons
- `FULL OUTER JOIN` reconciliation across dimensions
- `SELF JOIN` (repeat buyers, co-purchased products, same-city customer pairs)
- Join-fanout awareness and pre-aggregation best practices
