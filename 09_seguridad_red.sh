#!/bin/bash
# Red con Private Google Access (Terraform), llave propia (KMS) y Autoclass
source config.sh
gcloud services enable compute.googleapis.com cloudkms.googleapis.com
terraform -chdir=terraform init
terraform -chdir=terraform apply -var="project_id=$PROJECT_ID"

gcloud kms keyrings create rs-llavero --location=$REGION
gcloud kms keys create rs-llave --keyring=rs-llavero --location=$REGION --purpose=encryption
KEY=projects/$PROJECT_ID/locations/$REGION/keyRings/rs-llavero/cryptoKeys/rs-llave
GSA=$(gcloud storage service-agent --project=$PROJECT_ID | grep -o "service-[0-9]*@gs-project-accounts.iam.gserviceaccount.com")
gcloud kms keys add-iam-policy-binding rs-llave --keyring=rs-llavero --location=$REGION \
  --member=serviceAccount:$GSA --role=roles/cloudkms.cryptoKeyEncrypterDecrypter >/dev/null
sleep 30
gcloud storage buckets update gs://$BUCKET --default-encryption-key=$KEY --enable-autoclass
gcloud storage cp data/clientes.csv gs://$BUCKET/seguro/clientes.csv
gcloud storage buckets describe gs://$BUCKET
gcloud storage objects describe gs://$BUCKET/seguro/clientes.csv
gcloud compute networks subnets describe rs-subred --region=$REGION
