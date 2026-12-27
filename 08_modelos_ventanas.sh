#!/bin/bash
source config.sh
bq query --use_legacy_sql=false < sql/modelos.sql
bq query --use_legacy_sql=false < sql/ventanas.sql
bq ls rs_modelos
for v in ventana_fija ventana_deslizante ventana_sesion; do
  bq query --use_legacy_sql=false "SELECT * FROM rs_gold.$v ORDER BY inicio DESC LIMIT 8"
done
