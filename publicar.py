"""python3 publicar.py       -> 200 eventos de sensores
   python3 publicar.py demo  -> la tienda T03 se queda sin SKU001"""
import json, os, random, sys, time, uuid
from google.cloud import pubsub_v1

pub = pubsub_v1.PublisherClient()
tema = pub.topic_path(os.environ.get("PROJECT_ID", os.environ.get("GOOGLE_CLOUD_PROJECT")), "eventos-retail")

def evento(tienda, tipo, sku, valor):
    return {"evento_id": str(uuid.uuid4()), "ts": int(time.time()*1_000_000),
            "tienda_id": tienda, "tipo": tipo, "sku": sku, "valor": valor}

if sys.argv[1:] == ["demo"]:
    lote = [evento("T03", "stock", "SKU001", 2)]
else:
    rangos = {"stock": (0,40), "temperatura": (-22,-10), "gps_km": (0,12), "clic": (1,1)}
    lote = []
    for _ in range(200):
        tipo = random.choice(list(rangos))
        sku = f"SKU{random.randint(1,120):03d}" if tipo in ("stock","clic") else ""
        lote.append(evento(f"T{random.randint(1,16):02d}", tipo, sku,
                           float(random.randint(*rangos[tipo]))))

for f in [pub.publish(tema, json.dumps(e).encode()) for e in lote]:
    f.result()
print("Enviados:", len(lote))
