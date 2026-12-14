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

## Comparación con el artículo y el tablero del sistema
Referencia: Villa Vargas, Hurtado Avilés y Climent Hernández (2026), Cuando México tiembla: la historia contada por los datos, AZCATL, 4(6), 28–33.

- Coincidencias: Las dimensiones geográficas y económicas coinciden exactamente con las 32 entidades federativas reportadas por el artículo (INEGI CPV 2020 en dim_zonas y CE 2024 en dim_economia), y la mayor actividad sísmica se concentra en la franja del Pacífico sur (Oaxaca, Guerrero, Chiapas, Michoacán y Jalisco).
- Diferencias explicadas respecto al catálogo en vivo del SSN y el tablero:
  1. Corte temporal fijo (2025): El volcado del almacén congela los eventos históricos hasta la extracción de 2025, mientras que el catálogo público del SSN sigue acumulando sismos posteriores.
  2. Limpieza e imputación en hechos: dim_sismos descarta eventos con magnitud "no calculable" o sin coordenadas válidas, y fact_impacto_sismos_imputed conserva únicamente sismos asociables a una de las 32 entidades federativas con imputación de impacto_economico e indice_zscore (excluyendo epicentros en aguas internacionales).
  3. Muestra vs. volcado completo: Al ejecutar sobre la muestra verificada de practica4/proyecto-asignado/ en lugar de los volcados completos (69.4 MB en dim_sismos y 56.4 MB en fact_impacto_sismos_imputed), los totales absolutos son menores, pero el orden relativo por entidad y el modelo analítico se mantienen.