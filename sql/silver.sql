CREATE OR REPLACE TABLE rs_silver.dim_tienda AS
SELECT tienda_id, region, CAST(lat AS FLOAT64) lat, CAST(lon AS FLOAT64) lon
FROM rs_bronze.tiendas;

CREATE OR REPLACE TABLE rs_silver.dim_producto AS
SELECT sku, nombre, unidad_negocio,
  CAST(precio AS NUMERIC) precio, CAST(costo AS NUMERIC) costo
FROM rs_bronze.productos;

-- Enmascaramiento: sin nombre, correo cifrado y teléfono oculto
CREATE OR REPLACE TABLE rs_silver.dim_cliente AS
SELECT cliente_id, TO_HEX(SHA256(email)) email_hash,
  CONCAT('******', SUBSTR(telefono, -3)) telefono_masked,
  CAST(edad AS INT64) edad, region
FROM rs_bronze.clientes;

CREATE OR REPLACE TABLE rs_silver.inventario AS
SELECT tienda_id, sku, CAST(stock AS INT64) stock,
  CAST(stock_minimo AS INT64) stock_minimo
FROM rs_bronze.inventario;

-- Limpieza: quita duplicados y cantidades inválidas
CREATE OR REPLACE TABLE rs_silver.fact_ventas
PARTITION BY DATE(fecha) CLUSTER BY tienda_id, sku AS
SELECT linea_id, pedido_id, CAST(fecha AS TIMESTAMP) fecha, cliente_id,
  tienda_id, sku, CAST(cantidad AS INT64) cantidad,
  CAST(importe AS NUMERIC) importe, canal,
  CAST(costo_envio AS NUMERIC) costo_envio, CAST(dias_entrega AS INT64) dias_entrega
FROM rs_bronze.ventas
WHERE SAFE_CAST(cantidad AS INT64) > 0
QUALIFY ROW_NUMBER() OVER (PARTITION BY linea_id ORDER BY fecha) = 1;
