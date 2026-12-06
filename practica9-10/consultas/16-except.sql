-- TEMA     : Operaciones de conjuntos: EXCEPT
-- PREGUNTA : ¿Qué mascotas con diagnóstico de control de peso nunca han recibido el tratamiento de dieta de control de peso?
SELECT codigo_mascota FROM cita WHERE diagnostico = 'Control de peso'
EXCEPT
SELECT codigo_mascota FROM tratamiento WHERE descripcion = 'Dieta de control de peso'
ORDER BY codigo_mascota;
