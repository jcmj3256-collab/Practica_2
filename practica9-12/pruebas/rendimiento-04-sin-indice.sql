\echo '--- Consulta que NO aprovecha el índice (función sobre la columna) ---'
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM cita_historial WHERE EXTRACT(MONTH FROM fecha) = 3 AND EXTRACT(YEAR FROM fecha) = 2025;
\echo '--- Consulta que NO lo aprovecha (rango muy amplio) ---'
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM cita_historial WHERE fecha >= '2022-01-01';
