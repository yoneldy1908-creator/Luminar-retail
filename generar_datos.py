"""Data sintética de RetailSmart. Siempre genera lo mismo (semilla fija)."""
import csv, os, random
from datetime import datetime, timedelta

rng = random.Random(42)
os.makedirs("data", exist_ok=True)

def guardar(nombre, cabecera, filas):
    with open(f"data/{nombre}.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f); w.writerow(cabecera); w.writerows(filas)
    print(f"{nombre}: {len(filas)} filas")

# 8 regiones logísticas, 2 tiendas en cada una
centros = [(-12.05,-77.04),(-8.11,-79.03),(-6.77,-79.84),(-16.40,-71.54),
           (-13.53,-71.97),(-5.19,-80.63),(-12.07,-75.21),(-3.75,-73.25)]
tiendas = []
for r,(la,lo) in enumerate(centros,1):
    for _ in range(2):
        tiendas.append((f"T{len(tiendas)+1:02d}", f"R{r}",
                        round(la+rng.uniform(-.1,.1),4), round(lo+rng.uniform(-.1,.1),4)))

# 12 unidades de negocio, 10 productos cada una
unidades = ["Moda","Hogar","Electronica","Alimentos","Belleza","Deportes",
            "Juguetes","Libros","Mascotas","Ferreteria","Farmacia","Automotriz"]
productos = []
for u in unidades:
    for n in range(1,11):
        precio = round(rng.uniform(5,300),2)
        productos.append((f"SKU{len(productos)+1:03d}", f"{u} {n}", u, precio,
                          round(precio*rng.uniform(.5,.8),2)))

# Clientes con datos personales FALSOS, para practicar enmascaramiento
clientes = [(f"C{i:05d}", f"Cliente {i}", f"cliente{i}@example.com",
             f"9{rng.randrange(10**8):08d}", rng.randint(18,75), f"R{rng.randint(1,8)}")
            for i in range(1,5001)]

# Ventas 2026, con picos en Black Friday y Cyber Monday
dias = [datetime(2026,1,1)+timedelta(days=d) for d in range(354)]
pesos = [10 if (d.month,d.day) in ((11,27),(11,30)) else 1 for d in dias]
ventas = []
for i, dia in enumerate(sorted(rng.choices(dias, pesos, k=60000)), 1):
    c = rng.choice(clientes); p = rng.choice(productos)
    locales = [t for t in tiendas if t[1] == c[5]]
    t = rng.choice(locales) if rng.random() < .4 else rng.choice(tiendas)
    cerca = t[1] == c[5]
    q = rng.choices([1,2,3,4],[60,25,10,5])[0]
    ventas.append([f"L{i:06d}", f"P{i:06d}", dia+timedelta(seconds=rng.randrange(86400)),
        c[0], t[0], p[0], q, round(q*p[3],2), rng.choice(["app","web","tienda"]),
        round(rng.uniform(5,12) if cerca else rng.uniform(12,28),2),
        rng.randint(1,3) if cerca else rng.randint(3,8)])

# Errores a propósito, para demostrar la limpieza
for v in rng.sample(ventas, 300):
    v[6] = rng.choice(["", -1])
ventas += rng.sample(ventas, 600)   # duplicados

inventario = [(t[0], p[0], rng.randint(8,60), 10) for t in tiendas for p in productos]

guardar("tiendas", ["tienda_id","region","lat","lon"], tiendas)
guardar("productos", ["sku","nombre","unidad_negocio","precio","costo"], productos)
guardar("clientes", ["cliente_id","nombre","email","telefono","edad","region"], clientes)
guardar("ventas", ["linea_id","pedido_id","fecha","cliente_id","tienda_id","sku",
        "cantidad","importe","canal","costo_envio","dias_entrega"], ventas)
guardar("inventario", ["tienda_id","sku","stock","stock_minimo"], inventario)
