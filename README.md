# Lumina Retail: taller de arquitectura Big Data (data sintética)

Fuentes batch (CSV) y streaming (Pub/Sub) → Cloud Storage y BigQuery
(rs_bronze, rs_silver, rs_gold) → alertas, API en Cloud Run y dashboard.

Ejecutar en Cloud Shell, en orden:

    bash 01_datos.sh
    bash 02_bronze.sh
    bash 03_batch.sh
    bash 04_streaming.sh
    python3 publicar.py
    python3 publicar.py demo
    bash 05_gobierno.sh correo@ejemplo.com
    bash 06_api.sh

Cambiar el ID del proyecto en `config.sh`. Todos los datos son simulados.

## Módulos adicionales

07 Data Lake (tabla externa, Parquet, Iceberg) · 08 cuatro modelos y ventanas ·
09 red privada con Terraform, KMS y Autoclass · 10 Storage Transfer · 11 Dataform.
12 ráfaga de 20 000 eventos · 13 falla de una tienda.

## Clasificación de fuentes
IoT: temperatura, stock en estante, GPS. ERP: ventas, inventario, productos, tiendas.
Apps: clics, compras por app o web, clientes.
