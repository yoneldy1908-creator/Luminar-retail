-- Stock actual = último evento del sensor o, si no hay, el inventario base
CREATE OR REPLACE VIEW rs_gold.inventario_actual AS
WITH ultimo AS (
  SELECT tienda_id, sku, valor, ts FROM rs_bronze.eventos
  WHERE tipo = 'stock'
  QUALIFY ROW_NUMBER() OVER (PARTITION BY tienda_id, sku ORDER BY ts DESC) = 1
)
SELECT i.tienda_id, i.sku, COALESCE(CAST(u.valor AS INT64), i.stock) stock,
  i.stock_minimo, u.ts AS actualizado
FROM rs_silver.inventario i LEFT JOIN ultimo u USING (tienda_id, sku);

-- Stock bajo: sugiere la tienda más cercana que sí tiene el producto
CREATE OR REPLACE VIEW rs_gold.alertas_stock AS
SELECT a.tienda_id, a.sku, a.stock, a.actualizado,
  b.tienda_id AS tienda_apoyo, b.stock AS stock_apoyo,
  ROUND(ST_DISTANCE(ST_GEOGPOINT(ta.lon, ta.lat),
                    ST_GEOGPOINT(tb.lon, tb.lat)) / 1000, 1) AS km
FROM rs_gold.inventario_actual a
JOIN rs_gold.inventario_actual b
  ON a.sku = b.sku AND a.tienda_id != b.tienda_id AND b.stock > b.stock_minimo
JOIN rs_silver.dim_tienda ta ON ta.tienda_id = a.tienda_id
JOIN rs_silver.dim_tienda tb ON tb.tienda_id = b.tienda_id
WHERE a.actualizado IS NOT NULL AND a.stock < a.stock_minimo
QUALIFY ROW_NUMBER() OVER (PARTITION BY a.tienda_id, a.sku ORDER BY km, b.stock DESC) = 1;

-- Mantenimiento: frigoríficos fuera de rango
CREATE OR REPLACE VIEW rs_gold.alertas_frio AS
SELECT ts, tienda_id, valor AS temperatura FROM rs_bronze.eventos
WHERE tipo = 'temperatura' AND valor > -15;
