#!/bin/bash
# Data Lake: tabla externa (CSV), Parquet e Iceberg
source config.sh
q(){ bq query --use_legacy_sql=false "$1"; }
q "CREATE OR REPLACE EXTERNAL TABLE rs_bronze.ext_ventas_csv
   OPTIONS(format='CSV', uris=['gs://$BUCKET/raw/ventas.csv'], skip_leading_rows=1)"
q "EXPORT DATA OPTIONS(uri='gs://$BUCKET/lake/parquet/ventas-*.parquet', format='PARQUET', overwrite=true)
   AS SELECT * FROM rs_silver.fact_ventas"
q "CREATE OR REPLACE EXTERNAL TABLE rs_silver.ext_ventas_parquet
   OPTIONS(format='PARQUET', uris=['gs://$BUCKET/lake/parquet/*.parquet'])"
q "SELECT COUNT(*) filas FROM rs_silver.ext_ventas_parquet"

# Iceberg necesita una conexión de BigQuery hacia Cloud Storage
gcloud services enable bigqueryconnection.googleapis.com
bq mk --connection --location=US --connection_type=CLOUD_RESOURCE rs-lake
CSA=$(bq show --format=json --connection $PROJECT_ID.US.rs-lake | python3 -c 'import sys,json;print(json.load(sys.stdin)["cloudResource"]["serviceAccountId"])')
sleep 20
gcloud storage buckets add-iam-policy-binding gs://$BUCKET --member=serviceAccount:$CSA --role=roles/storage.objectAdmin >/dev/null
sleep 60
q "CREATE TABLE IF NOT EXISTS rs_silver.productos_iceberg (sku STRING, nombre STRING, precio NUMERIC)
   WITH CONNECTION \`$PROJECT_ID.US.rs-lake\`
   OPTIONS(file_format='PARQUET', table_format='ICEBERG', storage_uri='gs://$BUCKET/lake/iceberg/productos')"
q "INSERT INTO rs_silver.productos_iceberg SELECT sku, nombre, precio FROM rs_silver.dim_producto
   WHERE NOT EXISTS (SELECT 1 FROM rs_silver.productos_iceberg)"
q "UPDATE rs_silver.productos_iceberg SET precio = ROUND(precio * 0.9, 2) WHERE sku = 'SKU001'"
q "SELECT * FROM rs_silver.productos_iceberg ORDER BY sku LIMIT 5"
gcloud storage ls "gs://$BUCKET/lake/**" | head -20
