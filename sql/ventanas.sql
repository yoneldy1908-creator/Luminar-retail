-- Fija (tumbling): bloques de 1 minuto sin cruzarse
CREATE OR REPLACE VIEW rs_gold.ventana_fija AS
SELECT TIMESTAMP_BUCKET(ts, INTERVAL 1 MINUTE) inicio, tipo, COUNT(*) eventos
FROM rs_bronze.eventos GROUP BY inicio, tipo;

-- Deslizante (hopping): 5 minutos, avanza cada 1
CREATE OR REPLACE VIEW rs_gold.ventana_deslizante AS
SELECT TIMESTAMP_SUB(TIMESTAMP_TRUNC(ts, MINUTE), INTERVAL n MINUTE) inicio, COUNT(*) eventos
FROM rs_bronze.eventos, UNNEST(GENERATE_ARRAY(0, 4)) n GROUP BY inicio;

-- De sesión: se cierra tras 60 segundos sin eventos en la tienda
CREATE OR REPLACE VIEW rs_gold.ventana_sesion AS
WITH a AS (
  SELECT tienda_id, ts,
    IF(TIMESTAMP_DIFF(ts, LAG(ts) OVER w, SECOND) <= 60, 0, 1) nueva
  FROM rs_bronze.eventos WINDOW w AS (PARTITION BY tienda_id ORDER BY ts)),
b AS (SELECT tienda_id, ts, SUM(nueva) OVER (PARTITION BY tienda_id ORDER BY ts) sesion FROM a)
SELECT tienda_id, sesion, MIN(ts) inicio, MAX(ts) fin, COUNT(*) eventos
FROM b GROUP BY tienda_id, sesion;
