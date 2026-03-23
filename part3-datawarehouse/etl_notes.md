## ETL Decisions

### Decision 1 — Date Format Standardisation
**Problem:** The `date` column in `retail_transactions.csv` contained three inconsistent formats simultaneously: `DD/MM/YYYY` (e.g., `29/08/2023`), `DD-MM-YYYY` (e.g., `12-12-2023`), and the ISO standard `YYYY-MM-DD` (e.g., `2023-02-05`). SQL databases require a single, unambiguous date format to perform date arithmetic, `GROUP BY month`, and range filtering. Mixing these formats would either cause import errors or produce silently incorrect results.

**Resolution:** All dates were standardised to the ISO 8601 format `YYYY-MM-DD` before being inserted into the `dim_date` dimension table. Each `DD/MM/YYYY` and `DD-MM-YYYY` value was manually converted during the ETL INSERT phase. In a production ETL pipeline, this would be handled with a `TRY_PARSE` or `STR_TO_DATE()` function in the transformation step.

---

### Decision 2 — NULL / Missing Store City Handling
**Problem:** Several rows in `retail_transactions.csv` had an empty `store_city` field (e.g., `TXN5033`, `TXN5044`, `TXN5082`, `TXN5094`, `TXN5098`). Since `dim_store.city` is `NOT NULL`, importing these rows as-is would cause a constraint violation. Dropping these rows entirely would result in data loss and understated store revenues.

**Resolution:** Missing city values were imputed with the store's known city derived from the `store_name` field (e.g., `Mumbai Central` → `Mumbai`). Since the store name deterministically identifies the city, this is a safe, lossless substitution. The `dim_store` table stores the canonical city name, so any future rows for that store will be correctly resolved by the foreign key join.

---

### Decision 3 — Product Category Casing Normalisation
**Problem:** The `category` column used inconsistent casing across rows: `electronics` (all lowercase), `Electronics` (title case), `Grocery` (singular), and `Groceries` (plural) all referred to the same logical groupings. This means a `GROUP BY category` query would produce up to 4 separate rows for what should be 2 categories, making any BI report factually wrong.

**Resolution:** All category values were normalised to consistent title-case strings before loading into `dim_product`: `electronics` → `Electronics`, and `Grocery` → `Groceries`. This ensures that all aggregation queries (`SUM(revenue) GROUP BY category`) produce accurate, deduplicated results. In a production pipeline, this rule would be enforced as a lookup/mapping table in the transformation layer.
