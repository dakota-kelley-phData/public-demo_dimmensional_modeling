# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a dbt dimensional modeling project built on the **Classic Models** dataset (a scale model car retailer). It targets **Snowflake** and implements a three-layer medallion architecture: staging → intermediate → marts.

- **dbt profile**: `dim_model`
- **Target database**: `demo_dm`
- **dbt Cloud Project ID**: `524497`
- **Source data**: `sandbox.classic_models` (8 OLTP tables)

## Common Commands

```bash
# Install dependencies (run first)
dbt deps

# Build entire project (run + test)
dbt build

# Run models only
dbt run

# Run tests only
dbt test

# Run a single model and its tests
dbt build --select <model_name>

# Run a model and all upstream dependencies
dbt build --select +<model_name>

# Compile without executing
dbt compile

# Generate and serve docs
dbt docs generate && dbt docs serve

# Lint SQL
sqlfluff lint models/path/to/file.sql

# Auto-fix SQL lint violations
sqlfluff fix models/path/to/file.sql
```

## Architecture

### Layer Structure

| Layer | Schema | Materialization | Purpose |
|-------|--------|-----------------|---------|
| `models/staging/` | `stage` | view | Column selection and renaming from raw sources |
| `models/intermediate/` | `intermediate` | table | Hash key generation and business logic |
| `models/marts/` | `data_mart` | table | Dimensional model (dims and facts) exposed for BI |

### Model Naming Conventions

- `stg_<source>__<table>` — Staging models
- `int_<description>` — Intermediate models
- `dim_<entity>` — Dimension models
- `fct_<process>` — Fact models

### Key Design Decisions

1. **Hash Keys**: Intermediate models generate surrogate keys using `HASH(column)` (Snowflake built-in). Every intermediate model adds a `*_hk` column that becomes the primary key in marts.

2. **Constraint-Driven Testing**: Tests use `dbt_constraints.primary_key`, `dbt_constraints.unique_key`, and `dbt_constraints.foreign_key` (from the `Snowflake-Labs/dbt_constraints` package) rather than generic dbt tests.

3. **Multi-Environment Databases**: The `macros/system/generate_database_name.sql` macro controls database naming by target:
   - `sandbox` target → `SANDBOX`
   - `dev/test/prod` targets → `{ENV}_{DATABASE}` (e.g., `DEV_DIM_MODEL`)
   - `default` target → `DEV_{DATABASE}`

4. **Project Quality Targets**: `dbt_project_evaluator` enforces ≥75% documentation coverage and ≥75% test coverage across all models.

## SQL Style (SQLFluff — Snowflake dialect)

- Max line length: 120 characters
- Keywords, identifiers, functions, types: **UPPERCASE**
- Literals: **lowercase**
- Table aliases: explicit, minimum 3 characters
- Column aliases: explicit when transforming
- Indented JOINs and ON clauses

## Local Setup

`profiles.yml` is gitignored. Create it locally with Snowflake credentials using profile name `dim_model`. The source data must be accessible at `sandbox.classic_models`.

## Installed Packages

- `dbt-labs/dbt_utils` — General utility macros
- `Snowflake-Labs/dbt_constraints` — PK/FK/UK constraint enforcement
- `brooklyn-data/dbt_artifacts` — Artifact storage (uploads on prod runs via post-hook)
- `dbt-labs/dbt_project_evaluator` — Project quality scoring

## CI/CD

`python/run_and_monitor_dbt_cloud_job.py` triggers and polls dbt Cloud jobs. Required environment variables: `DBT_API_KEY`, `DBT_ACCOUNT_ID`, `DBT_PROJECT_ID`, `DBT_PR_JOB_ID`.
