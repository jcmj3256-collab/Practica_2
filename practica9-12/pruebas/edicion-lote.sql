-- Ejercicio 2.4: Edición de valores en lote dentro de una transacción
-- Caso de dominio: archivar tratamientos vencidos en tratamiento_historico,
-- eliminarlos de la tabla activa y actualizar el estado de mascotas sin actividad vigente.

CREATE TABLE IF NOT EXISTS tratamiento_historico (
  LIKE tratamiento INCLUDING DEFAULTS
);

BEGIN;

-- Conteos ANTES
SELECT
  (SELECT COUNT(*) FROM tratamiento) AS tratamiento_antes,
  (SELECT COUNT(*) FROM tratamiento_historico) AS historico_antes,
  (SELECT COUNT(*) FROM tratamiento) + (SELECT COUNT(*) FROM tratamiento_historico) AS total_antes;

-- 1. INSERT desde una consulta: mover tratamientos vencidos al histórico sin duplicar
INSERT INTO tratamiento_historico
SELECT t.*
FROM tratamiento t
WHERE t.fecha_vencimiento IS NOT NULL
  AND t.fecha_vencimiento < CURRENT_DATE
  AND NOT EXISTS (
    SELECT 1
    FROM tratamiento_historico h
    WHERE h.codigo_tratamiento = t.codigo_tratamiento
  );

-- 2. DELETE con subconsulta: borrar de tratamiento solo los ya respaldados en el histórico
DELETE FROM tratamiento
WHERE codigo_tratamiento IN (
  SELECT codigo_tratamiento FROM tratamiento_historico
);

-- 3. UPDATE con subconsulta: marcar inactivas mascotas con tratamiento archivado
--    que ya no tienen tratamientos vigentes ni citas futuras
UPDATE mascota
SET activo = FALSE
WHERE codigo_mascota IN (SELECT DISTINCT codigo_mascota FROM tratamiento_historico)
  AND codigo_mascota NOT IN (SELECT DISTINCT codigo_mascota FROM tratamiento)
  AND codigo_mascota NOT IN (
    SELECT DISTINCT codigo_mascota FROM cita WHERE fecha >= CURRENT_DATE
  );

-- Conteos DESPUÉS y comprobación de integridad (sin pérdidas ni duplicados)
SELECT
  (SELECT COUNT(*) FROM tratamiento) AS tratamiento_despues,
  (SELECT COUNT(*) FROM tratamiento_historico) AS historico_despues,
  (SELECT COUNT(*) FROM tratamiento) + (SELECT COUNT(*) FROM tratamiento_historico) AS total_despues,
  (
    SELECT COUNT(*) FROM (
      SELECT codigo_tratamiento FROM tratamiento
      UNION
      SELECT codigo_tratamiento FROM tratamiento_historico
    ) u
  ) AS codigos_unicos_totales;

-- Verificación de duplicados (debe devolver 0)
SELECT COUNT(*) AS duplicados_entre_tablas
FROM tratamiento t
INNER JOIN tratamiento_historico h
  ON h.codigo_tratamiento = t.codigo_tratamiento;

COMMIT;