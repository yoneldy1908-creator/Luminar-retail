#!/bin/bash
# Silver (limpieza y modelo estrella) y Gold (resultados)
source config.sh
for f in silver gold; do
  bq query --use_legacy_sql=false --maximum_bytes_billed=2000000000 < sql/$f.sql
done
bq query --use_legacy_sql=false 'SELECT
 (SELECT COUNT(*) FROM rs_bronze.ventas) filas_bronze,
 (SELECT COUNT(*) FROM rs_silver.fact_ventas) filas_silver'
bq query --use_legacy_sql=false 'SELECT * FROM rs_gold.kpi_envio'
