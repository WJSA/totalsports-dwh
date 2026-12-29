# TotalSports — Inventory Data Warehouse

A dimensional data warehouse for **TotalSports**, a fictional sporting-goods retail
chain, built as a Business Intelligence university project (UCAB). It models the flow
of inventory from suppliers into warehouses and from warehouses into stores, so the
business can analyze stock levels, sales and procurement cost across time, product and
location.

**Stack:** PostgreSQL · Pentaho Data Integration (Kettle) · Power BI

---

## Architecture

```mermaid
flowchart LR
    A["OLTP source<br/>(transactional schema)"] -->|8 Pentaho ETL<br/>transforms| B["Star schema<br/>(dimensional)"]
    B --> C["Power BI<br/>dashboard"]
```

The pipeline has three stages:

1. **OLTP source** — a normalized transactional schema (13 tables) representing the
   operational system: products, categories, brands, suppliers, warehouses, stores and
   their relationships.
2. **ETL** — 8 Pentaho transforms read from the OLTP schema, generate surrogate keys and
   load the dimensional model (including a fully generated time dimension).
3. **Star schema** — 6 dimensions and 2 inventory fact tables, ready for analytical
   querying and visualization.

---

## Star schema

```mermaid
erDiagram
    DIM_TIEMPO     ||--o{ FACT_INVENTARIO_ALMACENA : date
    DIM_PROVEEDOR  ||--o{ FACT_INVENTARIO_ALMACENA : supplier
    DIM_PRODUCTO   ||--o{ FACT_INVENTARIO_ALMACENA : product
    DIM_ALMACEN    ||--o{ FACT_INVENTARIO_ALMACENA : warehouse
    DIM_LOCALIDAD  ||--o{ FACT_INVENTARIO_ALMACENA : location

    DIM_TIEMPO     ||--o{ FACT_INVENTARIO_TIENDA : date
    DIM_PRODUCTO   ||--o{ FACT_INVENTARIO_TIENDA : product
    DIM_TIENDA     ||--o{ FACT_INVENTARIO_TIENDA : store
    DIM_ALMACEN    ||--o{ FACT_INVENTARIO_TIENDA : warehouse
    DIM_LOCALIDAD  ||--o{ FACT_INVENTARIO_TIENDA : location
```

**Dimensions:** `DIM_TIEMPO`, `DIM_PRODUCTO`, `DIM_PROVEEDOR`, `DIM_ALMACEN`,
`DIM_TIENDA`, `DIM_LOCALIDAD`.

**Fact tables (grain = one inventory movement):**

| Fact table | Grain | Key measures |
|---|---|---|
| `FACT_INVENTARIO_ALMACENA` | supplier → warehouse inbound | units supplied, product/shipping/total cost, stock on hand, dispatched |
| `FACT_INVENTARIO_TIENDA` | warehouse → store | units sold, stock on hand, units restocked |

Both facts use role-playing date keys (shipped / received / stored dates) against a
single `DIM_TIEMPO`.

---

## Repository layout

```
totalsports-dwh/
├── sql/
│   ├── oltp_schema.sql        # transactional schema (DDL only)
│   ├── oltp_build_seed.sql    # transactional schema + sample seed data (runnable)
│   └── star_schema.sql        # dimensional model (6 dims + 2 facts)
├── etl/                       # 8 Pentaho Data Integration transforms (.ktr)
│   ├── etl_dim_*.ktr
│   └── etl_fact_*.ktr
├── queries/
│   └── analytics.sql          # example analytical queries against the star schema
└── README.md
```

---

## How to run

1. **Create the source schema and load sample data** (PostgreSQL):
   ```bash
   psql -d totalsports -f sql/oltp_build_seed.sql
   ```
2. **Create the dimensional schema:**
   ```bash
   psql -d totalsports -f sql/star_schema.sql
   ```
3. **Run the ETL** — open the transforms in `etl/` with Pentaho Data Integration
   (Spoon) and run them in dependency order: dimensions first (`etl_dim_*`), then facts
   (`etl_fact_*`). Point the database connection at your PostgreSQL instance.
4. **Query / visualize** — run `queries/analytics.sql`, or connect Power BI to the
   `dimensional` schema.

---

## My role & credits

This was a team project for the Business Intelligence course at UCAB. My contribution
was the **data modeling (transactional + dimensional) and the ETL layer** (the Pentaho
transforms that populate the warehouse). The **Power BI dashboard** was built by a
teammate and is not included in this repository.
