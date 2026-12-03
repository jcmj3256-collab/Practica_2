SELECT codigo_mascota, COUNT(*) AS total_citas FROM cita GROUP BY codigo_mascota HAVING COUNT(*) >= 1 ORDER BY total_citas DESC;
