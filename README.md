# dbt Analytics Project — Subscription Business Model

A production-style [dbt](https://www.getdbt.com/) project demonstrating layered data modelling, data quality testing, and analytics engineering best practices. Built on dbt Core with DuckDB.

This project transforms raw customer and order data into a clean, tested, and documented analytics layer — following the same patterns used in production data teams.

---

## What this project demonstrates

- **Layered modelling** — a clear `source → staging → marts` architecture
- **Data quality testing** — generic tests (`unique`, `not_null`, `accepted_values`, `relationships`) plus custom singular tests for cross-column business rules
- **Source declarations** — raw data declared as dbt sources, not hard-coded references
- **Materialisation strategy** — staging models as views, marts as tables, configured by layer
- **Deduplication logic** — handling primary-key conflicts with window functions
- **Documentation & lineage** — auto-generated docs and a full DAG lineage graph
- **Version control** — clean Git history with a proper `.gitignore`

---

## Architecture

```
sources (raw)          staging (cleaning)        marts (business logic)
─────────────          ──────────────────        ──────────────────────
raw.raw_customers  →   stg_customers         ┐
                                             ├→  customer_metrics
raw.raw_orders     →   stg_orders            ┘
```

**Data flows through three layers, each with a single responsibility:**

| Layer | Purpose | Materialisation |
|-------|---------|-----------------|
| **Sources** | Declare raw tables loaded into the warehouse | — |
| **Staging** | Light cleaning: rename, cast types, standardise, deduplicate | View |
| **Marts** | Business aggregation: one row per customer with order metrics | Table |

---

## Models

### Staging (`models/staging/`)
- **`stg_customers`** — cleans customer records, derives `full_name`
- **`stg_orders`** — casts date types, standardises status to lowercase, derives an `is_completed` flag, and **deduplicates on `order_id`** using `row_number()` (keeps the most recent record on primary-key conflict)

### Marts (`models/marts/`)
- **`customer_metrics`** — one row per customer with `total_orders`, `total_spent` (completed orders only), and first/last order dates. Uses a `left join` to retain customers with zero orders.

---

## Data quality tests

| Test | Applied to | What it guarantees |
|------|-----------|--------------------|
| `unique` | `customer_id`, `order_id` | No duplicate primary keys |
| `not_null` | keys and foreign keys | No missing critical values |
| `accepted_values` | `status` | Only valid statuses (`completed`, `cancelled`, `returned`) |
| `relationships` | `stg_orders.customer_id` | Referential integrity — no orphan orders |
| **custom singular test** | completed orders | Completed orders must have a positive amount |

---

## Tech stack

- **dbt Core** — transformation and testing framework
- **DuckDB** — local analytical warehouse (zero-config)
- The same models run unchanged on BigQuery, Snowflake, or Redshift — only `profiles.yml` changes.

---

## Running the project

**Prerequisites:** Python 3.9+, `pip install dbt-duckdb`

```bash
# Load raw seed data into the warehouse
dbt seed

# Build all models (staging + marts)
dbt run

# Run all data quality tests
dbt test

# Generate and view documentation + lineage graph
dbt docs generate
dbt docs serve
```

---

## Project structure

```
dbt_project_A/
├── models/
│   ├── staging/
│   │   ├── stg_customers.sql
│   │   ├── stg_orders.sql
│   │   ├── schema.yml         # model tests & documentation
│   │   └── source.yml         # source declarations
│   └── marts/
│       └── customer_metrics.sql
├── tests/                     # custom singular tests
├── analyses/                  # ad-hoc analytical queries
├── seeds/                     # raw CSV data
└── dbt_project.yml            # project config & materialisation by layer
```

---

## Notes

This project uses seeds to simulate raw source data for a self-contained, reproducible demo. In a production setup, raw data would be loaded by an EL tool (e.g. Fivetran, Airbyte) and declared via sources — the modelling, testing, and documentation patterns remain identical.
