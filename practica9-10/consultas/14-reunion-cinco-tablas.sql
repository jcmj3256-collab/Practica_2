-- TEMA     : Reunión de tres o más tablas
-- PREGUNTA : ¿Qué tratamientos se han aplicado, a qué mascota, de quién es, qué veterinario atendió la cita y cuándo fue?
SELECT t.codigo_tratamiento, t.descripcion,
       m.nombre AS mascota,
       d.nombre || ' ' || d.apellidos AS dueno,
       v.nombre || ' ' || v.apellidos AS veterinario,
       c.fecha AS fecha_cita
FROM tratamiento t
JOIN cita c         ON c.codigo_mascota = t.codigo_mascota
                   AND c.codigo_cita    = t.codigo_cita
JOIN mascota m      ON m.codigo_mascota = c.codigo_mascota
JOIN dueno d        ON d.codigo_dueno = m.codigo_dueno
JOIN veterinario v  ON v.codigo_veterinario = c.codigo_veterinario
ORDER BY t.codigo_tratamiento;
