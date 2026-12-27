#!/bin/bash
# API privada en Cloud Run (se apaga sola cuando nadie la usa)
source config.sh
NUM=$(gcloud projects describe $PROJECT_ID --format='value(projectNumber)')
gcloud services enable run.googleapis.com cloudbuild.googleapis.com artifactregistry.googleapis.com
gcloud iam service-accounts create api-retail
SA=api-retail@$PROJECT_ID.iam.gserviceaccount.com
sleep 20
gcloud projects add-iam-policy-binding $PROJECT_ID --member=serviceAccount:$SA \
  --role=roles/bigquery.jobUser --condition=None --quiet >/dev/null
gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member=serviceAccount:$NUM-compute@developer.gserviceaccount.com \
  --role=roles/run.builder --condition=None --quiet >/dev/null
for obj in "SCHEMA rs_gold" "SCHEMA rs_silver" "TABLE rs_bronze.eventos"; do
  bq query --use_legacy_sql=false \
   "GRANT \`roles/bigquery.dataViewer\` ON $obj TO 'serviceAccount:$SA'"
done
gcloud run deploy api-retail --source api --region $REGION --service-account $SA \
  --no-allow-unauthenticated --max-instances 1 --min-instances 0 --quiet
URL=$(gcloud run services describe api-retail --region $REGION --format='value(status.url)')
echo $URL
curl -s -H "Authorization: Bearer $(gcloud auth print-identity-token)" $URL/alertas
