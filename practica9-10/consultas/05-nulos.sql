-- TEMA     : Condiciones: manejo de NULL
-- PREGUNTA : ¿Qué mascotas no tienen la edad registrada?
SELECT codigo_mascota, nombre, especie
FROM mascota
WHERE edad IS NULL
ORDER BY codigo_mascota;
