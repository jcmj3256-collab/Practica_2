-- TEMA     : Reunión de una tabla consigo misma
-- PREGUNTA : ¿Qué parejas de mascotas pertenecen al mismo dueño?
SELECT a.codigo_dueno, a.nombre AS mascota_1, b.nombre AS mascota_2
FROM mascota a
JOIN mascota b
  ON a.codigo_dueno = b.codigo_dueno
 AND a.codigo_mascota < b.codigo_mascota
ORDER BY a.codigo_dueno, a.codigo_mascota, b.codigo_mascota;
