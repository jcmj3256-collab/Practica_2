-- TEMA     : Reunión externa
-- PREGUNTA : ¿Cuántas mascotas tiene cada dueño, incluyendo los dueños que no tienen ninguna?
SELECT d.codigo_dueno, d.nombre, d.apellidos, COUNT(m.codigo_mascota) AS mascotas
FROM dueno d
LEFT JOIN mascota m ON m.codigo_dueno = d.codigo_dueno
GROUP BY d.codigo_dueno, d.nombre, d.apellidos
ORDER BY mascotas DESC, d.codigo_dueno;
