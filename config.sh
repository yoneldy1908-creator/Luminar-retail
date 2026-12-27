# Usa el proyecto que esté seleccionado en Cloud Shell
export PROJECT_ID=$(gcloud config get-value project 2>/dev/null)
export BUCKET=retailsmart-$PROJECT_ID
export REGION=us-central1
echo "Proyecto: $PROJECT_ID"
