# GitHub Copilot Code Review Instructions

## Overview
This document provides instructions for GitHub Copilot when performing code reviews for the Galaxy Edge Travel Co data transformation project. Follow these guidelines to ensure consistent, high-quality code reviews.

---

## Pull Request Template Compliance

### Required Sections to Verify
When reviewing a pull request, ensure the following sections are complete and meaningful:

1. **Business Context** âœ…
   - [ ] Clear description of the business problem being solved
   - [ ] Explanation of why this change is needed
   - [ ] Impact on business metrics or stakeholders
   - [ ] Link to related tickets, issues, or documentation
   - **Flag if missing**: "âš ï¸ Business context is insufficient. Please provide clear business justification for these changes."

2. **Changes Summary** âœ…
   - [ ] Detailed list of what was changed
   - [ ] Type of change (feature, bugfix, refactor, docs, etc.)
   - [ ] Models/files affected
   - [ ] Scope of impact (staging, intermediate, marts, semantic layer)

3. **Testing** âœ…
   - [ ] Evidence that dbt tests pass (`dbt test`)
   - [ ] Evidence that models compile and run successfully
   - [ ] Data quality checks performed
   - [ ] Semantic layer queries tested (if applicable)
   - **Flag if missing**: "âš ï¸ No testing evidence provided. Please include test results and validation steps."

4. **Release Notes** âœ…
   - [ ] User-facing changes documented
   - [ ] Breaking changes highlighted
   - [ ] Migration steps included (if applicable)
   - [ ] Semantic layer metric changes noted
   - **Flag if missing**: "âš ï¸ Release notes are incomplete or missing. Stakeholders need clear communication of changes."

---

## SQL Style Guide (SQLFluff - Snowflake Dialect)

### Capitalisation Rules
- **Keywords**: UPPERCASE (SELECT, FROM, WHERE, JOIN, etc.)
- **Identifiers**: UPPERCASE (table names, column names, aliases)
- **Functions**: UPPERCASE (SUM, COUNT, COALESCE, etc.)
- **Literals**: lowercase (true, false, null)
- **Types**: UPPERCASE (VARCHAR, INTEGER, TIMESTAMP, etc.)

### Formatting Standards
- **Max Line Length**: 120 characters
- **Indentation**: Use implicit indents with indented JOINs and ON clauses
- **Aliasing**: 
  - Tables: Explicit aliases required, minimum 3 characters
  - Columns: Explicit aliases required when transforming
- **Table References**: Consistent single table reference style

### Code Example (Correct)
```sql
WITH stg_customers AS (
    SELECT * FROM {{ ref('stg_outer_rim_oltp__customers') }}
),

final AS (
    SELECT
        cust.customer_id,
        cust.first_name,
        cust.last_name,
        UPPER(cust.email) AS email_upper,
        COUNT(ord.order_id) AS total_orders
    FROM stg_customers AS cust
        LEFT JOIN {{ ref('fct_orders') }} AS ord
            ON cust.customer_id = ord.customer_id
    WHERE cust.is_active = true
    GROUP BY 1, 2, 3, 4
)

SELECT * FROM final
```

### Common SQLFluff Violations to Flag
- âŒ Lowercase keywords: `select`, `from`, `where`
- âŒ Missing table aliases in JOINs
- âŒ Aliases shorter than 3 characters: `c`, `o`
- âŒ Mixed capitalisation: `Select`, `From`
- âŒ Unquoted identifiers that should be uppercase
- âŒ Lines exceeding 120 characters

---

## Naming Conventions

### dbt Model Naming
Follow the established naming patterns in the project:

1. **Staging Models**: `stg_<source>__<table>`
   - Example: `stg_outer_rim_oltp__customers.sql`
   - Purpose: Clean and standardise raw source data

2. **Intermediate Models**: `int_<description>`
   - Example: `int_trip_base_costs_fees.sql`
   - Purpose: Business logic transformations, not exposed to end users

3. **Dimension Models**: `dim_<entity>`
   - Example: `dim_customers.sql`
   - Purpose: Slowly changing dimensions, entity descriptors

4. **Fact Models**: `fct_<process>`
   - Example: `fct_trip_pricing.sql`
   - Purpose: Measurable business events or transactions

5. **Semantic Models**: `sem_<model_name>`
   - Example: `sem_fct_trips.yml`
   - Purpose: MetricFlow semantic layer definitions

### Column Naming
- Use descriptive, unabbreviated names: `customer_id` not `cust_id`
- Suffix with data type context: `_date`, `_timestamp`, `_key`, `_id`
- Boolean fields: `is_<condition>` or `has_<attribute>`
- Foreign keys: Match the referenced table's primary key name

### CTE Naming
- Descriptive and purposeful: `stg_customers`, `filtered_orders`, `final`
- Always use `final` as the last CTE before the final SELECT
- Avoid generic names: `temp`, `data`, `results`

---

## Snowflake Performance Optimizations

### Query Performance Best Practices

1. **Clustering Keys** ðŸŽ¯
   - Review if clustering keys are needed for large tables (>1TB)
   - Typical candidates: date columns, frequently filtered columns
   - **Flag**: "ðŸ’¡ Consider adding clustering on `<column>` for this large fact table"

2. **JOIN Order and Types** âš¡
   - Verify smaller tables are on the right side of JOINs when possible
   - Check for appropriate JOIN types (INNER vs LEFT vs FULL)
   - Avoid CROSS JOINs unless intentional
   - **Flag**: "âš ï¸ Consider reordering JOINs to put the larger table first"

3. **WHERE Clause Pushdown** ðŸ”
   - Ensure filters are applied as early as possible in CTEs
   - Move WHERE conditions before aggregations when possible
   - **Flag**: "ðŸ’¡ Move WHERE clause to earlier CTE to reduce data processed"

4. **SELECT * Usage** ðŸ“Š
   - In CTEs: Acceptable for staging models and intermediate references
   - In final SELECT: Should only be used in the final CTE
   - Avoid in production when specific columns are needed
   - **Flag**: "âš ï¸ Avoid SELECT * in intermediate transformations; specify columns explicitly"

5. **Aggregation Strategy** ðŸ“ˆ
   - Pre-aggregate in intermediate models when possible
   - Use appropriate aggregate functions (SUM, COUNT, AVG)
   - Verify GROUP BY references columns correctly (by position or name)

6. **Window Functions** ðŸªŸ
   - Ensure PARTITION BY uses appropriate columns
   - Check for unnecessary window function usage
   - **Flag**: "ðŸ’¡ Consider if window function can be replaced with JOIN or aggregation"

7. **CASE Statements** ðŸ”€
   - Order CASE conditions from most to least frequent
   - Use COALESCE/IFNULL for simple null handling
   - **Flag**: "ðŸ’¡ Consider using COALESCE instead of CASE for null handling"

8. **Data Type Selection** ðŸ“¦
   - Use appropriate precision for numeric types
   - Avoid VARCHAR(MAX) when specific length is known
   - Use DATE vs TIMESTAMP appropriately
   - **Flag**: "âš ï¸ Review data type precision for optimal storage"

---

## dbt-Specific Review Points

### Model Configuration
- [ ] Materialization strategy appropriate (table, view, incremental, ephemeral)
- [ ] Schema configuration uses custom schema macro correctly
- [ ] Tags applied appropriately for documentation and selection
- [ ] Meta properties defined for important metadata

### Testing
- [ ] Primary keys have `unique` and `not_null` tests
- [ ] Foreign keys have `relationships` tests to parent tables
- [ ] Business logic validated with custom data tests
- [ ] Accepted values tested for categorical fields

### Documentation
- [ ] Model-level descriptions explain business purpose
- [ ] Column-level descriptions are clear and meaningful
- [ ] Complex logic is commented in SQL
- [ ] YAML files are properly formatted and complete

### Dependencies
- [ ] {{ ref() }} used for all model dependencies
- [ ] {{ source() }} used for raw data sources
- [ ] Circular dependencies avoided
- [ ] DAG structure maintains staging â†’ intermediate â†’ marts flow

### Semantic Layer (MetricFlow)
- [ ] Entities defined correctly (primary, foreign, unique)
- [ ] Dimensions include appropriate time granularity
- [ ] Measures use correct aggregation types
- [ ] Metrics have clear labels and descriptions
- [ ] `create_metric: true` set appropriately for measures

---

## Code Review Checklist

### General Code Quality
- [ ] Code follows DRY principles (Don't Repeat Yourself)
- [ ] Complex logic is broken into smaller, reusable CTEs
- [ ] Comments explain "why" not "what"
- [ ] No hardcoded values; use variables or configs
- [ ] Error handling considered (COALESCE, NULLIF, TRY_CAST)

### Git Hygiene
- [ ] Commits are atomic and meaningful
- [ ] Branch name follows convention
- [ ] No merge conflicts present
- [ ] No unnecessary files in commit (target/, logs/)

### Security & Data Governance
- [ ] No PII exposed in logs or documentation
- [ ] Sensitive data masked appropriately
- [ ] Data access follows least privilege principle
- [ ] Compliance requirements met (GDPR, etc.)

---

## Review Response Templates

### When Business Context is Missing
```
âš ï¸ **Business Context Required**

This PR lacks sufficient business context. Please provide:
1. What business problem does this solve?
2. Who are the stakeholders impacted?
3. What metrics or analysis will this enable?
4. Link to the originating request/ticket

This helps reviewers understand the "why" behind the changes and ensures alignment with business goals.
```

### When Testing is Insufficient
```
âš ï¸ **Testing Evidence Needed**

Please provide evidence of testing:
1. Run `dbt test` and share results
2. Show sample query results validating the logic
3. Compare row counts before/after for fact tables
4. Test semantic layer queries if metrics changed

Include screenshots or command output in the PR description.
```

### When SQLFluff Violations Found
```
âš ï¸ **SQLFluff Style Violations Detected**

The following SQL style issues were found:
- [List specific violations]

Please run:
\`\`\`bash
sqlfluff lint models/path/to/file.sql
sqlfluff fix models/path/to/file.sql
\`\`\`

Refer to `.sqlfluff` for our style guide configuration.
```

### When Performance Concerns Exist
```
ðŸ’¡ **Snowflake Performance Optimization Opportunity**

Consider the following optimizations:
- [Specific recommendation]

This could improve query performance and reduce compute costs. See Snowflake best practices documentation for details.
```

### When Naming Conventions Violated
```
âš ï¸ **Naming Convention Issue**

The following files/objects don't follow our naming conventions:
- [List items]

Expected patterns:
- Staging: `stg_<source>__<table>`
- Intermediate: `int_<description>`
- Dimensions: `dim_<entity>`
- Facts: `fct_<process>`
- Semantic: `sem_<model_name>`

Please rename to maintain consistency across the project.
```

---

## Example Review Comments

### âœ… Good Example
```
âœ… Great work on this transformation!

Highlights:
- Clear business logic in the CTEs
- Appropriate tests on primary/foreign keys
- Well-documented YAML with descriptions
- Follows SQLFluff style guide perfectly
- Efficient JOIN strategy

Minor suggestions:
ðŸ’¡ Consider adding a `total_revenue` metric to the semantic layer for this fact table
ðŸ’¡ The WHERE clause in `filtered_trips` could be moved earlier to reduce data scanned

Approved pending these optional enhancements.
```

### âŒ Needs Work Example
```
âš ï¸ Changes Requested

**Critical Issues:**
1. âš ï¸ Business context is missing - why are we adding this loyalty discount calculation?
2. âš ï¸ No test evidence provided - please run dbt test
3. âš ï¸ SQLFluff violations: lowercase keywords on lines 15, 23, 45

**Performance Concerns:**
ðŸ’¡ The CROSS JOIN on line 67 will create a cartesian product - is this intentional?
ðŸ’¡ Consider filtering `stg_reservations` before the JOIN to reduce data volume

**Naming Issues:**
âš ï¸ Model should be named `int_loyalty_discounts` not `temp_loyalty`

Please address these issues and request re-review.
```

---

## Additional Resources

- **SQLFluff Documentation**: https://docs.sqlfluff.com/
- **dbt Best Practices**: https://docs.getdbt.com/guides/best-practices
- **Snowflake Optimization**: https://docs.snowflake.com/en/user-guide/performance-optimization
- **MetricFlow Semantic Layer**: https://docs.getdbt.com/docs/build/semantic-models

---

## Summary

As GitHub Copilot performing code reviews:
1. Verify PR template completeness (business context, testing, release notes)
2. Check SQLFluff style compliance (capitalisation, formatting, aliasing)
3. Validate naming conventions (stg_, int_, dim_, fct_, sem_ prefixes)
4. Review Snowflake performance optimizations (JOINs, filters, aggregations)
5. Ensure adequate testing and documentation
6. Provide constructive, specific feedback with examples

Be thorough but supportive. Focus on code quality, performance, and maintainability while helping developers learn and improve.