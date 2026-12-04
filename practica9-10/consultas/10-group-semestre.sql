-- TEMA     : Agrupación: GROUP BY con filtro previo
-- PREGUNTA : En el segundo semestre de 2026, ¿qué diagnósticos se repitieron al menos 30 veces?
SELECT diagnostico, COUNT(*) AS citas
FROM cita
WHERE diagnostico IS NOT NULL
  AND fecha >= '2026-07-01'
GROUP BY diagnostico
HAVING COUNT(*) >= 30
ORDER BY citas DESC, diagnostico;
