-- TEMA     : Reunión interna
-- PREGUNTA : ¿Qué citas han tenido los gatos? Muestre el nombre del gato, la fecha y el diagnóstico.
SELECT m.nombre AS mascota, c.codigo_cita, c.fecha, c.diagnostico
FROM mascota m
JOIN cita c ON c.codigo_mascota = m.codigo_mascota
WHERE m.especie = 'Gato'
ORDER BY c.fecha, m.nombre;
