-- TEMA     : Funciones agregadas
-- PREGUNTA : ¿Cuántas mascotas hay, de cuántas se conoce la edad y cuál es la edad promedio, mínima y máxima?
SELECT COUNT(*)              AS mascotas,
       COUNT(edad)           AS con_edad,
       COUNT(peso_ideal)     AS con_peso_ideal,
       ROUND(AVG(edad), 2)   AS edad_promedio,
       MIN(edad)             AS edad_minima,
       MAX(edad)             AS edad_maxima
FROM mascota;
