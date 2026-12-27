#!/bin/bash
# Cuenta de servicio y permisos para Dataform
source config.sh
gcloud services enable dataform.googleapis.com
NUM=$(gcloud projects describe $PROJECT_ID --format='value(projectNumber)')
gcloud beta services identity create --service=dataform.googleapis.com --quiet
gcloud iam service-accounts create dataform-rs
SA=dataform-rs@$PROJECT_ID.iam.gserviceaccount.com
sleep 30
for rol in bigquery.dataEditor bigquery.jobUser; do
  gcloud projects add-iam-policy-binding $PROJECT_ID --member=serviceAccount:$SA \
    --role=roles/$rol --condition=None --quiet >/dev/null
done
for rol in serviceAccountTokenCreator serviceAccountUser; do
  gcloud iam service-accounts add-iam-policy-binding $SA \
    --member=serviceAccount:service-$NUM@gcp-sa-dataform.iam.gserviceaccount.com --role=roles/iam.$rol >/dev/null
done
echo "Listo: $SA"
