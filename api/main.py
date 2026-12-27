import os
from flask import Flask, jsonify
from google.cloud import bigquery

app = Flask(__name__)
bq = bigquery.Client()

def consultar(sql):
    cfg = bigquery.QueryJobConfig(maximum_bytes_billed=200_000_000)
    return jsonify([dict(f) for f in bq.query(sql, job_config=cfg).result()])

@app.get("/alertas")
def alertas():
    return consultar("SELECT * FROM rs_gold.alertas_stock ORDER BY actualizado DESC LIMIT 20")

@app.get("/kpi-envio")
def kpi():
    return consultar("SELECT tipo_envio, pedidos, CAST(costo_promedio AS FLOAT64) costo_promedio, dias_promedio FROM rs_gold.kpi_envio")
