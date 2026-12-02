-- TEMA     : Operaciones de conjuntos: UNION
-- PREGUNTA : ¿Qué mascotas han tenido problemas de oído, ya sea por un diagnóstico de otitis o por un tratamiento de limpieza de oídos?
SELECT codigo_mascota FROM cita WHERE diagnostico = 'Otitis leve'
UNION
SELECT codigo_mascota FROM tratamiento WHERE descripcion = 'Limpieza de oídos'
ORDER BY codigo_mascota;
