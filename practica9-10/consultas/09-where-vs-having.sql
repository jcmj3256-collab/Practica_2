-- TEMA     : Agrupación: WHERE contra HAVING
-- PREGUNTA : Entre las mascotas de más de 3 años, ¿qué especies tienen más de 10 y cuál es su edad promedio?
SELECT especie, COUNT(*) AS mascotas, ROUND(AVG(edad), 1) AS edad_promedio
FROM mascota
WHERE edad > 3
GROUP BY especie
HAVING COUNT(*) > 10
ORDER BY especie;
