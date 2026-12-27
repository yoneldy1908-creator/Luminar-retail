#!/bin/bash
# Pub/Sub -> BigQuery y vistas de alertas
source config.sh
NUM=$(gcloud projects describe $PROJECT_ID --format='value(projectNumber)')
bq mk --table --time_partitioning_field ts rs_bronze.eventos \
  evento_id:STRING,ts:TIMESTAMP,tienda_id:STRING,tipo:STRING,sku:STRING,valor:FLOAT
gcloud pubsub topics create eventos-retail
gcloud beta services identity create --service=pubsub.googleapis.com --quiet
bq add-iam-policy-binding \
  --member=serviceAccount:service-$NUM@gcp-sa-pubsub.iam.gserviceaccount.com \
  --role=roles/bigquery.dataEditor $PROJECT_ID:rs_bronze.eventos
sleep 30
gcloud pubsub subscriptions create eventos-bq --topic=eventos-retail \
  --bigquery-table=$PROJECT_ID:rs_bronze.eventos --use-table-schema
bq query --use_legacy_sql=false < sql/alertas.sql
pip install --user -q google-cloud-pubsub
