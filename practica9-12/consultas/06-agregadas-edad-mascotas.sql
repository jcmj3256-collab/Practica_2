SELECT COUNT(*) AS total_mascotas, COUNT(edad) AS mascotas_con_edad, MIN(edad) AS edad_minima, MAX(edad) AS edad_maxima, ROUND(AVG(edad), 2) AS edad_promedio FROM mascota;
