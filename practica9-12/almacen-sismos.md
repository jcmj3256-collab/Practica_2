# Consultas Analíticas sobre el Almacén Asignado — Sismos (Ejercicio 3.4)

Esquema estrella del almacén: `fact_impacto_sismos_imputed` con las dimensiones `dim_zonas` (32 entidades, INEGI CPV 2020), `dim_economia` (32 entidades, INEGI CE 2024), `dim_tiempo` (marcas UTC del SSN) y `dim_sismos` (catálogo SSN-UNAM).

## Consulta 1 · Ranking nacional y participación porcentual por entidad (`dim_zonas`)
Agrupa por entidad federativa y usa las funciones de ventana `DENSE_RANK()` y `SUM(...) OVER ()` para clasificar a los estados por actividad sísmica e impacto económico.

```sql
SELECT
  z.nom_ent AS entidad,
  COUNT(*) AS total_sismos,
  ROUND(AVG(s.magnitud)::numeric, 2) AS magnitud_promedio,
  MAX(s.magnitud) AS magnitud_maxima,
  ROUND(SUM(f.impacto_economico)::numeric, 2) AS impacto_economico_total,
  DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS ranking_sismicidad,
  ROUND((100.0 * COUNT(*) / SUM(COUNT(*)) OVER ())::numeric, 2) AS pct_nacional
FROM fact_impacto_sismos_imputed f
INNER JOIN dim_zonas z ON z.id_zonas = f.id_zonas
INNER JOIN dim_sismos s ON s.id_sismo = f.id_sismo
GROUP BY z.nom_ent
ORDER BY ranking_sismicidad ASC, entidad ASC;

SELECT
  t.anio,
  COUNT(*) AS sismos_anio,
  SUM(COUNT(*)) OVER (ORDER BY t.anio) AS sismos_acumulados,
  COUNT(*) - LAG(COUNT(*)) OVER (ORDER BY t.anio) AS variacion_vs_anio_anterior,
  MAX(s.magnitud) AS magnitud_maxima_anio,
  ROUND(SUM(f.impacto_economico)::numeric, 2) AS impacto_anual
FROM fact_impacto_sismos_imputed f
INNER JOIN dim_tiempo t ON t.id_tiempo = f.id_tiempo
INNER JOIN dim_sismos s ON s.id_sismo = f.id_sismo
GROUP BY t.anio
ORDER BY t.anio ASC;

WITH impacto_trimestral AS (
  SELECT
    z.nom_ent AS entidad,
    t.anio,
    t.trimestre,
    COUNT(*) AS sismos_trimestre,
    ROUND(SUM(f.impacto_economico)::numeric, 2) AS impacto_trimestral,
    ROUND(e.valor_agregado::numeric, 2) AS valor_agregado_entidad,
    ROW_NUMBER() OVER (
      PARTITION BY z.nom_ent
      ORDER BY SUM(f.impacto_economico) DESC, t.anio DESC, t.trimestre DESC
    ) AS pos_en_entidad
  FROM fact_impacto_sismos_imputed f
  INNER JOIN dim_zonas z ON z.id_zonas = f.id_zonas
  INNER JOIN dim_tiempo t ON t.id_tiempo = f.id_tiempo
  INNER JOIN dim_economia e ON e.id_economia = f.id_economia
  GROUP BY z.nom_ent, t.anio, t.trimestre, e.valor_agregado
)
SELECT
  entidad,
  anio,
  trimestre,
  sismos_trimestre,
  impacto_trimestral,
  valor_agregado_entidad,
  pos_en_entidad
FROM impacto_trimestral
WHERE pos_en_entidad <= 3
ORDER BY entidad ASC, pos_en_entidad ASC;
``` 