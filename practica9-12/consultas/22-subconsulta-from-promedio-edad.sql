SELECT m.codigo_mascota, m.nombre, m.edad, prom.edad_media FROM mascota m CROSS JOIN (SELECT ROUND(AVG(edad), 2) AS edad_media FROM mascota) prom WHERE m.edad >= prom.edad_media;
