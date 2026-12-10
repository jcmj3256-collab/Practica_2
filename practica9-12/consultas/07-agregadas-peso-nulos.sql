SELECT COUNT(*) AS total_filas, COUNT(peso_ideal) AS con_peso_ideal, SUM(peso_ideal) AS suma_peso_ideal, ROUND(AVG(peso_ideal), 2) AS promedio_peso_ideal FROM mascota;
