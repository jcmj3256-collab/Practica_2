SELECT especie, COUNT(*) AS total_mascotas, ROUND(AVG(edad), 2) AS edad_promedio FROM mascota WHERE activo = TRUE GROUP BY especie HAVING COUNT(*) >= 1;
