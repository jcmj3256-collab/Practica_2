-- TEMA     : Agrupación: HAVING
-- PREGUNTA : ¿Qué veterinarios han atendido más de 40 citas y cuántas?
SELECT codigo_veterinario, COUNT(*) AS citas
FROM cita
GROUP BY codigo_veterinario
HAVING COUNT(*) > 40
ORDER BY citas DESC, codigo_veterinario;
