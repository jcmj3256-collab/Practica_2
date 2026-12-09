\echo '--- CREATE INDEX + ANALYZE ---'
CREATE INDEX idx_cita_historial_fecha ON cita_historial (fecha);
ANALYZE cita_historial;
\echo '--- DESPUES del índice ---'
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM cita_historial WHERE fecha BETWEEN '2025-03-01' AND '2025-03-07';
