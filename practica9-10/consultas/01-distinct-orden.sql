-- TEMA     : Proyección, duplicados y orden
-- PREGUNTA : ¿Qué combinaciones de especie y sexo existen entre las mascotas, ordenadas por especie y, dentro de ella, por sexo descendente?
SELECT DISTINCT especie, sexo
FROM mascota
ORDER BY especie, sexo DESC;
