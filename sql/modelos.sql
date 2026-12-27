CREATE SCHEMA IF NOT EXISTS rs_modelos OPTIONS(location='US');

-- Copo de nieve: las dimensiones se dividen
CREATE OR REPLACE TABLE rs_modelos.copo_unidad AS
SELECT DISTINCT TO_HEX(MD5(unidad_negocio)) unidad_id, unidad_negocio FROM rs_silver.dim_producto;
CREATE OR REPLACE TABLE rs_modelos.copo_producto AS
SELECT sku, nombre, TO_HEX(MD5(unidad_negocio)) unidad_id, precio FROM rs_silver.dim_producto;

-- Data Vault: hubs (llaves), link (relación) y satélite (detalle)
CREATE OR REPLACE TABLE rs_modelos.hub_cliente AS
SELECT TO_HEX(MD5(cliente_id)) cliente_hk, cliente_id, CURRENT_TIMESTAMP() fecha_carga, 'clientes.csv' origen
FROM rs_silver.dim_cliente;
CREATE OR REPLACE TABLE rs_modelos.hub_producto AS
SELECT TO_HEX(MD5(sku)) producto_hk, sku, CURRENT_TIMESTAMP() fecha_carga, 'productos.csv' origen
FROM rs_silver.dim_producto;
CREATE OR REPLACE TABLE rs_modelos.link_venta AS
SELECT TO_HEX(MD5(linea_id)) venta_hk, TO_HEX(MD5(cliente_id)) cliente_hk,
  TO_HEX(MD5(sku)) producto_hk, CURRENT_TIMESTAMP() fecha_carga, 'ventas.csv' origen
FROM rs_silver.fact_ventas;
CREATE OR REPLACE TABLE rs_modelos.sat_producto AS
SELECT TO_HEX(MD5(sku)) producto_hk, nombre, unidad_negocio, precio, CURRENT_TIMESTAMP() fecha_carga
FROM rs_silver.dim_producto;

-- Tabla única (OBT): todo junto
CREATE OR REPLACE TABLE rs_modelos.obt_ventas AS
SELECT f.*, p.nombre producto, p.unidad_negocio, t.region region_tienda, c.region region_cliente, c.edad
FROM rs_silver.fact_ventas f
JOIN rs_silver.dim_producto p USING (sku)
JOIN rs_silver.dim_tienda t USING (tienda_id)
JOIN rs_silver.dim_cliente c USING (cliente_id);

-- Datos geoespaciales
CREATE OR REPLACE TABLE rs_silver.dim_tienda_geo AS
SELECT tienda_id, region, ST_GEOGPOINT(lon, lat) ubicacion FROM rs_silver.dim_tienda;
