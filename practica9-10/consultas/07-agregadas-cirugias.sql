-- TEMA     : Funciones agregadas
-- PREGUNTA : ¿Cuántas cirugías han hecho en total los veterinarios y cuántas por cirujano, como mínimo, máximo y en promedio?
SELECT COUNT(*)                 AS veterinarios,
       COUNT(num_cirugias)      AS con_cirugias,
       SUM(num_cirugias)        AS total_cirugias,
       MIN(num_cirugias)        AS minimo,
       MAX(num_cirugias)        AS maximo,
       ROUND(AVG(num_cirugias), 1) AS promedio
FROM veterinario;
