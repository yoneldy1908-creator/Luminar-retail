"""Envía 20 000 clics de golpe y mide cuánto tarda."""
import json, os, random, time, uuid
from google.cloud import pubsub_v1

pub = pubsub_v1.PublisherClient()
tema = pub.topic_path(os.environ["PROJECT_ID"], "eventos-retail")
inicio = time.time()
envios = []
for _ in range(20000):
    e = {"evento_id": f"cyber-{uuid.uuid4()}", "ts": int(time.time()*1_000_000),
         "tienda_id": f"T{random.randint(1,16):02d}", "tipo": "clic",
         "sku": f"SKU{random.randint(1,120):03d}", "valor": 1.0}
    envios.append(pub.publish(tema, json.dumps(e).encode()))
for f in envios:
    f.result()
print(f"Enviados: {len(envios)} en {time.time()-inicio:.1f} segundos")
