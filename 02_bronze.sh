#!/bin/bash
# Carga los CSV tal como vienen (todo texto)
source config.sh
for capa in rs_bronze rs_silver rs_gold; do
  bq --location=US mk --dataset $PROJECT_ID:$capa 2>/dev/null || echo "$capa ya existe"
done
for t in tiendas productos clientes ventas inventario; do
  esquema=$(head -1 data/$t.csv | tr -d '\r' | sed 's/,/:STRING,/g; s/$/:STRING/')
  bq --location=US load --replace --source_format=CSV --skip_leading_rows=1 \
    rs_bronze.$t gs://$BUCKET/raw/$t.csv $esquema
done
bq query --use_legacy_sql=false 'SELECT table_id, row_count FROM rs_bronze.__TABLES__ ORDER BY 1'
