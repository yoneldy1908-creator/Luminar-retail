#!/bin/bash
# Genera los datos y los sube a Cloud Storage
source config.sh
gcloud services enable bigquery.googleapis.com storage.googleapis.com pubsub.googleapis.com
python3 generar_datos.py
gcloud storage buckets describe gs://$BUCKET >/dev/null 2>&1 || \
gcloud storage buckets create gs://$BUCKET --location=$REGION \
  --uniform-bucket-level-access --public-access-prevention --soft-delete-duration=0
gcloud storage cp data/*.csv gs://$BUCKET/raw/
gcloud storage ls -l gs://$BUCKET/raw/
