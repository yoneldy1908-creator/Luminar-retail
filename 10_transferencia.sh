#!/bin/bash
# Canal de ingesta con Storage Transfer Service (de bucket a bucket)
source config.sh
gcloud services enable storagetransfer.googleapis.com
gcloud transfer authorize --add-missing
sleep 30
gcloud transfer jobs create gs://$BUCKET/raw/ gs://$BUCKET/transferido/
sleep 60
gcloud transfer jobs list
gcloud storage ls gs://$BUCKET/transferido/
