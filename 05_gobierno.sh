#!/bin/bash
# Etiquetas, metadata, enmascaramiento y usuario analista
source config.sh
for par in "rs_bronze:crudo:restringido" "rs_silver:limpio:interno" "rs_gold:resultados:analistas"; do
  IFS=: read ds dom acc <<< "$par"
  bq update --set_label dominio:$dom --set_label acceso:$acc $PROJECT_ID:$ds
done
gcloud storage objects update "gs://$BUCKET/raw/*.csv" --update-custom-metadata=origen=sintetico,capa=raw
gcloud storage objects update gs://$BUCKET/raw/clientes.csv --update-custom-metadata=datos_personales=si,clasificacion=restringido
gcloud storage objects describe gs://$BUCKET/raw/clientes.csv
bq query --use_legacy_sql=false 'SELECT cliente_id, email, telefono FROM rs_bronze.clientes ORDER BY 1 LIMIT 5'
bq query --use_legacy_sql=false 'SELECT cliente_id, email_hash, telefono_masked FROM rs_silver.dim_cliente ORDER BY 1 LIMIT 5'

gcloud services enable iamcredentials.googleapis.com
gcloud iam service-accounts create analista --display-name="Analista de Gold"
SA=analista@$PROJECT_ID.iam.gserviceaccount.com
sleep 30
bq query --use_legacy_sql=false "GRANT \`roles/bigquery.dataViewer\` ON SCHEMA rs_gold TO 'serviceAccount:$SA'"
gcloud projects add-iam-policy-binding $PROJECT_ID --member=serviceAccount:$SA \
  --role=roles/bigquery.jobUser --condition=None --quiet >/dev/null
gcloud iam service-accounts add-iam-policy-binding $SA \
  --member=user:$(gcloud config get-value account) --role=roles/iam.serviceAccountTokenCreator
echo "Espera 2 minutos y ejecuta: bash probar_analista.sh"
