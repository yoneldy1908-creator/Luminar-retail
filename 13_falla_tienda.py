"""python3 falla_tienda.py caida     -> la tienda T05 guarda sus eventos localmente
   python3 falla_tienda.py recupera  -> al volver, los envía"""
import json, os, sys, time, uuid

ARCHIVO = "buffer_T05.jsonl"
if sys.argv[1] == "caida":
    with open(ARCHIVO, "w") as f:
        for stock in (8, 5, 1):
            f.write(json.dumps({"evento_id": f"falla-{uuid.uuid4()}",
                "ts": int(time.time()*1_000_000), "tienda_id": "T05",
                "tipo": "stock", "sku": "SKU010", "valor": float(stock)}) + "\n")
            time.sleep(1)
    print("Sin conexión: 3 eventos guardados en", ARCHIVO)
elif sys.argv[1] == "recupera":
    from google.cloud import pubsub_v1
    pub = pubsub_v1.PublisherClient()
    tema = pub.topic_path(os.environ["PROJECT_ID"], "eventos-retail")
    lineas = open(ARCHIVO).read().splitlines()
    for f in [pub.publish(tema, l.encode()) for l in lineas]:
        f.result()
    print("Conexión recuperada: reenviados", len(lineas))
