-- TEMA     : Condiciones: LIKE
-- PREGUNTA : ¿Qué dueños tienen «Cruz» en alguno de sus apellidos?
SELECT codigo_dueno, nombre, apellidos
FROM dueno
WHERE apellidos LIKE '%Cruz%'
ORDER BY apellidos, nombre;
