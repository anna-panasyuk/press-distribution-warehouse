# Press Distribution Warehouse

An Oracle OLTP database and star-schema data warehouse modeling a press distribution company — customers order newspapers and magazines from a network of points of sale, and the warehouse supports analytical reporting on top of that operational data.

Built for an Advanced Database Techniques course at Kielce University of Technology. The brief: design a normalized operational database around one core business transaction, then build a data warehouse on top of it, write an ETL pipeline to move data between them, and prove that the same 15 analytical queries produce identical results — and run faster — on the warehouse.

## What's in here

**Operational database** (`p_05_*` tables, 3NF, 16 tables): customers place orders for press titles at points of sale. Orders track both the quantity ordered and quantity actually delivered, so partial fulfillment is visible. Addresses are normalized through a 4-level geographic hierarchy (country → region → city → street) shared by customers, publishers, and points of sale.

**Data warehouse** (`h_05_*` tables, star schema, 16 dimensions + 1 fact table): `h_05_fakt_zamowienie` is the fact table, surrounded by geographic, time, business, and entity dimensions. Two derived measures (net value, delivered value) are pre-computed during ETL instead of being recalculated in every query.

**ETL** (PL/SQL): truncates and reloads the warehouse on every run, dimensions before facts (referential integrity), with a sentinel record (`'BRAK'`) standing in for orders with no employee assigned, since the fact table enforces `NOT NULL` on all foreign keys.

**15 analytical queries**, 3 each across 5 operator types, every query written twice — once against the OLTP tables, once against the warehouse — and verified to return identical results:
- `ro_*` — ROLLUP (hierarchical subtotals: city → category → publisher → title; country → region → city)
- `cu_*` — CUBE (all combinations: category × point type, publisher × payment method, language × order status)
- `po_*` — windowed partitions (`SUM/MIN/MAX OVER PARTITION BY`, percentage-of-total breakdowns)
- `fr_*` — ranking functions (`ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`)
- `ok_*` — window functions (`LAG`/`LEAD` for quarter-over-quarter trends, `FIRST_VALUE`/`LAST_VALUE`, running totals)

## Why it's structured this way

Every query follows the same three-level pattern on the warehouse side: aggregate from the fact table only, apply the window/ranking function on top of that aggregate, then join dimension tables last using `(+)` outer joins purely to attach display labels. Aggregation never happens after the join — that keeps the fact-table scan cheap and the dimension joins free of any row-multiplication risk.

The payoff shows up directly in the query code. The same analysis that takes 7–9 tables and ~39 lines against the normalized OLTP schema takes 1 fact table + 1–4 dimensions and ~28 lines against the warehouse — roughly a 25% reduction, just from not having to walk paths like `order → point of sale → street → city → region → country` every time.

## Project structure

```
01-baza/                  operational database
  baza.sql                 DDL — creates all 16 p_05_* tables
  dane_baza.bat            batch loader — runs sqlldr for all 16 tables in dependency order
  generuj_dane.py          synthetic data generator (referential integrity preserved)
  dane/                    generated CSVs, one per table
  struktury_kontrolne/     SQL*Loader .ctl control files, one per table
  erd/                     ERD diagram (PNG)

02-hurtownia/              data warehouse
  hurtownia.sql            DDL — creates all h_05_* dimension and fact tables
  dane_hurtownia.sql       ETL procedures — p_05_* to h_05_* transformation
  erd/                     star schema diagram (PNG)

03-zapytania/              analytical queries
  ro_01.sql … ro_03.sql     ROLLUP
  cu_01.sql … cu_03.sql     CUBE
  po_01.sql … po_03.sql     computational partitions
  fr_01.sql … fr_03.sql     ranking functions
  ok_01.sql … ok_03.sql     window functions
```

Each query file contains both versions (OLTP and warehouse) with comments marking the three-level structure, plus a one-line description of the business question it answers.

## Running it locally

Needs Oracle Database (tested on Oracle Free 23, via Docker) and SQL*Loader.

```bash
# 1. Create the operational schema
sqlplus user/password@FREEPDB1 @01-baza/baza.sql

# 2. Load data
cd 01-baza
./dane_baza.bat   # edit USERNAME/PASSWORD/HOST/INSTANCE constants at the top first

# 3. Create the warehouse schema and run the ETL
sqlplus user/password@FREEPDB1 @02-hurtownia/hurtownia.sql
sqlplus user/password@FREEPDB1 @02-hurtownia/dane_hurtownia.sql

# 4. Run any query against either schema
sqlplus user/password@FREEPDB1 @03-zapytania/ro_01.sql
```

Data volumes: dictionary tables 10 rows, geographic dictionaries 10–40 rows, core entities 50–500 rows, the order fact table — **100,000 rows**.

## Results

Measured on the full 100,000-row dataset in SQL Developer: total execution time across all 15 queries was 0.55s on the operational database vs. 0.47s on the warehouse — about 1.17x faster on average, with the biggest single-query gain on `po_01` (0.10s → 0.08s), which collapses a 7-table join down to a single fact-table scan.

At this data volume the absolute time difference is small — the real win is in the query code itself, which is shorter, flatter, and doesn't need to be re-derived every time someone wants to slice the data a different way.
