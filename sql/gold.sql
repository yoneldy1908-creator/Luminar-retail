-- Informes operativos
CREATE OR REPLACE TABLE rs_gold.ventas_diarias AS
SELECT DATE(f.fecha) dia, t.region, p.unidad_negocio, f.canal,
  COUNT(DISTINCT f.pedido_id) pedidos, SUM(f.cantidad) unidades,
  SUM(f.importe) ingresos
FROM rs_silver.fact_ventas f
JOIN rs_silver.dim_tienda t USING (tienda_id)
JOIN rs_silver.dim_producto p USING (sku)
GROUP BY 1,2,3,4;

-- Envío desde la misma región frente a otra región
CREATE OR REPLACE TABLE rs_gold.kpi_envio AS
SELECT IF(t.region = c.region, 'misma region', 'otra region') tipo_envio,
  COUNT(*) pedidos, ROUND(AVG(f.costo_envio), 2) costo_promedio,
  ROUND(AVG(f.dias_entrega), 1) dias_promedio
FROM rs_silver.fact_ventas f
JOIN rs_silver.dim_tienda t USING (tienda_id)
JOIN rs_silver.dim_cliente c USING (cliente_id)
GROUP BY 1;

-- Plan de inventario: demanda de 28 días llevada a 7, frente al stock
CREATE OR REPLACE TABLE rs_gold.plan_reposicion AS
WITH demanda AS (
  SELECT tienda_id, sku, SUM(cantidad) / 4 AS demanda_7d
  FROM rs_silver.fact_ventas
  WHERE DATE(fecha) BETWEEN '2026-11-22' AND '2026-12-19'
  GROUP BY 1,2
)
SELECT i.tienda_id, i.sku, i.stock, d.demanda_7d,
  CAST(CEIL(d.demanda_7d + i.stock_minimo - i.stock) AS INT64) AS pedir
FROM rs_silver.inventario i JOIN demanda d USING (tienda_id, sku)
WHERE d.demanda_7d + i.stock_minimo > i.stock;
