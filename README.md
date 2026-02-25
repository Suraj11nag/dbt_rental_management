# DBT Rental Management

---

## Overview

This project models rental property data for a property management company using **dbt on Snowflake**. Raw source data is cleaned, joined, and transformed into analyst-ready reporting tables that answer business questions about revenue, occupancy, pricing, and amenities.

The data covers **50 listings** across Boston neighborhoods over a **one year period** from July 2021 to July 2022.

---

## Database Setup

### Snowflake Structure

| Object    | Name                    | Purpose                                        |
| --------- | ----------------------- | ---------------------------------------------- |
| Warehouse | `COMPUTE_WH`            | Compute resource for running queries           |
| Database  | `dbt_rental_management` | Main project database                          |
| Schema    | `RAW`                   | Stores raw source tables loaded from CSV files |
| Schema    | `DEV`                   | Stores all dbt-built views and tables          |
| Role      | `TRANSFORM`             | Used by dbt — reads from RAW, writes to DEV    |
| Role      | `REPORTER`              | Used by BI tools — read only access to DEV     |
| User      | `dbt`                   | Service user for dbt transformations           |
| User      | `PRESET`                | Service user for BI reporting                  |

Two roles are used so each user only has the access they need. The `dbt` user is a service account — it connects programmatically using a private key and cannot log into the Snowflake UI directly.

---

### Raw Source Tables

| Table                     | Description                                        | Rows   |
| ------------------------- | -------------------------------------------------- | ------ |
| `raw_listings`            | One row per rental property listing                | 50     |
| `raw_calendar`            | One row per listing per date (Jul 2021 — Jul 2022) | 18,249 |
| `raw_amenities_changelog` | History of amenity changes per listing             | 100    |
| `raw_generated_reviews`   | Synthetic review scores per listing                | 5,833  |

---

### Data Flow

```
RAW schema
   raw_listings
   raw_calendar
   raw_amenities_changelog
   raw_generated_reviews
         |
         | dbt TRANSFORM role reads from RAW
         v
DEV schema
   stg_*  (views)  →  int_*  (views)  →  mart_*  (tables)
         |
         | REPORTER role reads from DEV only
         v
   BI Tools / Analysts
```

---

## Project Structure

```
dbt_rental_management/
├── dbt_project.yml
├── profiles.yml
├── macros/
│   └── clean_price.sql
├── models/
│   ├── staging/
│   │   ├── sources.yml
│   │   ├── schema.yml
│   │   ├── stg_listings.sql
│   │   ├── stg_calender.sql
│   │   ├── stg_amenities_changelog.sql
│   │   └── stg_generated_review.sql
│   ├── intermediate/
│   │   ├── int_amenities_changelog_scd.sql
│   │   ├── int_calendar_enriched.sql
│   │   ├── int_availability_runs.sql
│   │   └── int_reviews_daily_agg.sql
│   └── mart/
│       ├── schema.yml
│       ├── mart_listing_daily.sql
│       ├── mart_listing_amenities.sql
│       └── mart_listing_stays.sql
└── analyses/
    ├── q1_amenity_revenue.sql
    ├── q2_neighborhood_pricing.sql
    ├── q3a_max_stay.sql
    └── q3b_max_stay_amenity_filter.sql
```

---

## Layer Descriptions

### Staging (`stg_`) — materialized as views

Reads directly from raw source tables. Cleans and types the data only — no business logic.

- Casts price strings like `"$125.00"` to numbers using the `clean_price` macro
- Casts date strings to proper timestamp and date types
- Renames columns to consistent readable names
- Parses JSON amenity arrays using `LATERAL FLATTEN`

### Intermediate (`int_`) — materialized as views

Joins staging tables together and adds business logic.

- `int_amenities_changelog_scd` — tracks when amenities changed so we know what a listing had on any specific date
- `int_calendar_enriched` — joins calendar to listing info, adds `is_reserved` and `revenue_usd`
- `int_availability_runs` — finds consecutive blocks of available dates per listing
- `int_reviews_daily_agg` — aggregates reviews to listing and date level

### Mart (`mart_`) — materialized as tables

Final analyst-facing tables. Materialized as tables so queries are fast.

| Mart                     | Grain                         | What it answers                         |
| ------------------------ | ----------------------------- | --------------------------------------- |
| `mart_listing_daily`     | listing + date                | Revenue, occupancy, pricing, reviews    |
| `mart_listing_amenities` | listing + amenity             | Amenity history and point-in-time flags |
| `mart_listing_stays`     | listing + availability window | Max stay duration per listing           |

---

## Macros

### `clean_price`

The price cleaning logic is used in both `stg_listings` and `stg_calender`. Rather than repeating it in every model, it is wrapped in a macro so if the format ever changes it only needs to be fixed in one place.

```sql
-- macros/clean_price.sql
{% macro clean_price(column_name) %}
    TRY_TO_NUMBER(REPLACE({{ column_name }}, '$', ''))
{% endmacro %}
```

Used in staging models like this:

```sql
{{ clean_price('price') }} AS price
```

---

## sources.yml

Defines the raw source tables so staging models use `{{ source() }}` instead of hardcoded table paths. If the database or schema name changes, it only needs updating here.

```yaml
version: 2

sources:
  - name: raw
    database: dbt_rental_management
    schema: RAW
    tables:
      - name: raw_listings
      - name: raw_calendar
      - name: raw_amenities_changelog
      - name: raw_generated_reviews
```

Used in staging models like this:

```sql
FROM {{ source('raw', 'raw_listings') }}
```

---

## schema.yml

Defines data quality tests for staging models.

```yaml
version: 2

models:
  - name: stg_listings
    columns:
      - name: listing_id
        tests:
          - unique
          - not_null
      - name: neighborhood
        tests:
          - not_null
      - name: price
        tests:
          - not_null

  - name: stg_calender
    columns:
      - name: listing_id
        tests:
          - not_null
      - name: date
        tests:
          - not_null
      - name: is_available
        tests:
          - not_null
          - accepted_values:
              arguments:
                values: [true, false]

  - name: stg_amenities_changelog
    columns:
      - name: listing_id
        tests:
          - not_null
      - name: changed_at
        tests:
          - not_null
      - name: amenity
        tests:
          - not_null

  - name: stg_generated_review
    columns:
      - name: review_id
        tests:
          - unique
          - not_null
      - name: listing_id
        tests:
          - not_null
      - name: review_score
        tests:
          - not_null
          - accepted_values:
              arguments:
                values: [1, 2, 3, 4, 5]
```

---

## Setup Instructions

```bash
# 1. Install dbt
pip install dbt-snowflake

# 2. Configure profiles.yml with your Snowflake credentials

# 3. Load CSV files into RAW schema tables in Snowflake

# 4. Run all models
dbt run

# 5. Run data quality tests
dbt test
```

### profiles.yml

```yaml
dbt_rental_management:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: <your_account>
      user: dbt
      private_key_path: <path_to_private_key>
      role: TRANSFORM
      database: dbt_rental_management
      warehouse: COMPUTE_WH
      schema: DEV
      threads: 1
```
