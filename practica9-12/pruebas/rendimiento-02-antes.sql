\echo '--- ANTES del índice ---'
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM cita_historial WHERE fecha BETWEEN '2025-03-01' AND '2025-03-07';
