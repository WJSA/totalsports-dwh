-- =====================================================================
-- Example analytical queries against the star schema (schema: dimensional)
-- Run after loading the warehouse with the Pentaho ETL transforms.
-- =====================================================================
SET search_path TO dimensional;

-- 1) Top 10 best-selling products by store (units sold)
SELECT  t.DESC_TIEND              AS store,
        p.NOMB_PROD               AS product,
        SUM(f.CANT_VEND)          AS units_sold
FROM        FACT_INVENTARIO_TIENDA f
JOIN        DIM_PRODUCTO p ON p.SK_DIM_PRODUCTO = f.SK_DIM_PRODUCTO
JOIN        DIM_TIENDA   t ON t.SK_DIM_TIENDA   = f.SK_DIM_TIEND
GROUP BY    t.DESC_TIEND, p.NOMB_PROD
ORDER BY    units_sold DESC
LIMIT 10;

-- 2) Units sold by category and month
SELECT  ti.COD_ANNIO              AS year,
        ti.DESC_MES               AS month,
        p.NOMB_CAT                AS category,
        SUM(f.CANT_VEND)          AS units_sold
FROM        FACT_INVENTARIO_TIENDA f
JOIN        DIM_PRODUCTO p ON p.SK_DIM_PRODUCTO = f.SK_DIM_PRODUCTO
JOIN        DIM_TIEMPO   ti ON ti.SK_DIM_TIEMPO = f.SK_DIM_TIEMPO_FECHA_DESC
GROUP BY    ti.COD_ANNIO, ti.COD_MES, ti.DESC_MES, p.NOMB_CAT
ORDER BY    ti.COD_ANNIO, ti.COD_MES, units_sold DESC;

-- 3) Total procurement cost by supplier (warehouse inbound)
SELECT  pr.NOMBRE                 AS supplier,
        pr.NOMB_EST               AS state,
        SUM(f.CANTIDAD_PROVEE)    AS units_supplied,
        ROUND(SUM(f.COSTO_TOTAL)::numeric, 2) AS total_cost
FROM        FACT_INVENTARIO_ALMACENA f
JOIN        DIM_PROVEEDOR pr ON pr.SK_DIM_PROVEEDOR = f.SK_DIM_PROVEEDOR
GROUP BY    pr.NOMBRE, pr.NOMB_EST
ORDER BY    total_cost DESC;

-- 4) Current stock on hand by state (warehouse location)
SELECT  l.NOMB_EST                AS state,
        SUM(f.CANT_EXIST)         AS stock_on_hand
FROM        FACT_INVENTARIO_ALMACENA f
JOIN        DIM_LOCALIDAD l ON l.SK_DIM_LOCALIDAD = f.SK_DIM_LOCALIDAD_ALMACEN
GROUP BY    l.NOMB_EST
ORDER BY    stock_on_hand DESC;

-- 5) Stock turnover ratio by product at store level (sold vs. stock on hand)
SELECT  p.NOMB_PROD               AS product,
        SUM(f.CANT_VEND)          AS units_sold,
        SUM(f.CANT_EXIST)         AS stock_on_hand,
        ROUND( SUM(f.CANT_VEND)::numeric
               / NULLIF(SUM(f.CANT_EXIST), 0), 2) AS turnover_ratio
FROM        FACT_INVENTARIO_TIENDA f
JOIN        DIM_PRODUCTO p ON p.SK_DIM_PRODUCTO = f.SK_DIM_PRODUCTO
GROUP BY    p.NOMB_PROD
ORDER BY    turnover_ratio DESC;
