\echo '--- Tamaño ---'
SELECT pg_size_pretty(pg_relation_size('cita_historial')) AS tabla,
       pg_size_pretty(pg_relation_size('idx_cita_historial_fecha')) AS indice_fecha,
       pg_size_pretty(pg_relation_size('cita_historial_pkey')) AS indice_pk;
\timing on
\echo '--- INSERT masivo de 100,000 filas CON índice de fecha ---'
INSERT INTO cita_historial
SELECT g,1+(g*7)%405,1+(g*13)%22,DATE '2021-01-01'+(g*17)%2000,TIME '08:00'+((g*31)%600)*INTERVAL '1 minute','Control general'
FROM generate_series(300001,400000) g;
DROP INDEX idx_cita_historial_fecha;
\echo '--- INSERT masivo de 100,000 filas SIN índice de fecha ---'
INSERT INTO cita_historial
SELECT g,1+(g*7)%405,1+(g*13)%22,DATE '2021-01-01'+(g*17)%2000,TIME '08:00'+((g*31)%600)*INTERVAL '1 minute','Control general'
FROM generate_series(400001,500000) g;
