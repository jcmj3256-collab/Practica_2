-- TEMA     : Proyección, duplicados y orden
-- PREGUNTA : ¿Cómo quedan los veterinarios ordenados con los cirujanos primero, dentro de ellos por más cirugías y, a igualdad, por apellido?
SELECT codigo_veterinario, nombre, apellidos, es_cirujano, num_cirugias
FROM veterinario
ORDER BY es_cirujano DESC, num_cirugias DESC NULLS LAST, apellidos;
