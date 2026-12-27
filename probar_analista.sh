#!/bin/bash
source config.sh
SA=analista@$PROJECT_ID.iam.gserviceaccount.com
TOKEN=$(gcloud auth print-access-token --impersonate-service-account=$SA)
for t in rs_gold.kpi_envio rs_bronze.clientes; do
  echo "== $t"
  curl -s -X POST -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
   https://bigquery.googleapis.com/bigquery/v2/projects/$PROJECT_ID/queries \
   -d "{\"query\":\"SELECT * FROM $t\",\"useLegacySql\":false,\"location\":\"US\"}" \
   | grep -E '"totalRows"|"message"'
done
