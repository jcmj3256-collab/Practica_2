-- TEMA     : Condiciones: BETWEEN e IN
-- PREGUNTA : ¿Qué citas del último trimestre de 2026 tuvieron diagnóstico de otitis leve o de gastroenteritis?
SELECT codigo_mascota, codigo_cita, fecha, diagnostico
FROM cita
WHERE fecha BETWEEN '2026-10-01' AND '2026-12-31'
  AND diagnostico IN ('Otitis leve', 'Gastroenteritis')
ORDER BY fecha, codigo_mascota;
