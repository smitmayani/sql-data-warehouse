# SQL Data Warehouse

A SQL Server data warehouse that turns six raw CRM and ERP files into a star schema for sales reporting, using bronze, silver and gold layers.

This is a guided project based on [Data With Baraa's SQL Data Warehouse Project](https://github.com/DataWithBaraa/sql-data-warehouse-project). See [what I changed](#what-i-changed).

## Architecture

```mermaid
flowchart LR
    CRM[CRM files] --> B[Bronze: raw tables]
    ERP[ERP files] --> B
    B --> S[Silver: cleaned tables]
    S --> G[Gold: star schema views]
    G --> R[Reporting]
```

| Layer | Content | Load |
|---|---|---|
| Bronze | Source data as delivered | `BULK INSERT`, full reload |
| Silver | Deduplicated, standardised and corrected data | Stored procedure, full reload |
| Gold | `dim_customers`, `dim_products`, `fact_sales` | Views |

## Data model

```mermaid
erDiagram
    dim_customers ||--o{ fact_sales : customer_key
    dim_products ||--o{ fact_sales : product_key
```

| Object | Rows |
|---|---|
| `gold.dim_customers` | 18,484 |
| `gold.dim_products` (current versions) | 295 |
| `gold.fact_sales` | 60,398 |

## Cleaning rules

- Keep the latest record for each customer
- Standardise gender, marital status, country and product line values
- Convert integer dates and set invalid ones to `NULL` (19 order dates)
- Recalculate inconsistent sales and prices (35 rows)
- Derive product end dates from the next version's start date
- Align customer and category keys between CRM and ERP

## What I changed

- Corrected price handling so negative prices are repaired without using an invalid sales value
- Replaced length-based date checks with `TRY_CONVERT`, so impossible dates cannot stop the load
- Made gender matching independent of database collation
- Made the silver load re-raise errors, so a failed run is visible to a scheduler
- Combined eight data quality checks in one script

## Run it

You need SQL Server 2017 or later.

1. Download the CSV files from the [original project](https://github.com/DataWithBaraa/sql-data-warehouse-project/tree/main/01_datasets).
2. Run `scripts/init_database.sql`. **It drops any existing database called `DataWarehouse`.**
3. Run `scripts/bronze/ddl_bronze.sql` and `scripts/silver/ddl_silver.sql`.
4. Set your file paths in `scripts/bronze/proc_load_bronze.sql`, then run it and `scripts/silver/proc_load_silver.sql`.
5. Load the data:
   ```sql
   EXEC bronze.load_bronze;
   EXEC silver.load_silver;
   ```
6. Run `scripts/gold/ddl_gold.sql`, then `tests/quality_checks.sql`. Every check should return 0.

## Limitations

- Each run reloads everything; there is no incremental load.
- Surrogate keys are generated in views, so they can change when the data changes.
- The product dimension keeps only current versions, not history.

## License

MIT. Original project © Baraa Khatib Salkini.
