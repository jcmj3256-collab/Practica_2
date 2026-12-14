# Ficha del Proyecto Asignado — Sistema de Visualización de Datos Sísmicos de México (Sismos)

- **Grupo:** 3CV2
- **Equipo:** Fernando García Verduzco (`FERVERDZ18`) y José Carlos Muñoz Jaimes (`jcmj3256-collab`)
- **Repositorio de trabajo del equipo:** https://github.com/jcmj3256-collab/Practica_2
- **Fork del almacén actualizado con mejoras (Parcial 3):** https://github.com/FERVERDZ18/Seismic_Data_Geosciences (etiqueta `v1.0-mejoras-parcial3`)

## Primer parcial · Diseño y lectura de partida

### Repositorio y lectura del artículo original
- **Artículo original:** Villa Vargas, J. M., Hurtado Avilés, G., & Climent Hernández, J. A. (2026). *Cuando México tiembla: la historia contada por los datos*. AZCATL Revista de Divulgación en Ciencias, Ingeniería e Innovación, 4(6), 28–33. **DOI:** https://doi.org/10.24275/AZC2026E1004
- **Repositorio original revisado:** https://github.com/gabrielhuav/Seismic-Data-Visualization-System (revisión `8569667`)
- **Fork del equipo:** https://github.com/FERVERDZ18/Seismic-Data-Visualization-System
- **Resumen del problema y datos:** El sistema aborda la dificultad de interpretar registros sísmicos técnicos del Servicio Sismológico Nacional (SSN) al transformarlos en visualizaciones abiertas (PHP, JavaScript, Docker y PostgreSQL) e integrarlos con información demográfica y económica del INEGI (Censo de Población y Vivienda 2020 y Censos Económicos 2024) en un esquema estrella (`fact_impacto_sismos_imputed`, `dim_sismos`, `dim_zonas`, `dim_economia`, `dim_tiempo`).

### Capturas del primer parcial

![Artículo original en AZCATL](parcial1/01-articulo-original.png)
*Figura 1.1. Artículo original en AZCATL con título, autores y DOI (`10.24275/AZC2026E1004`).*

![Repositorio original en GitHub](parcial1/02-repo-original.png)
*Figura 1.2. Repositorio original `gabrielhuav/Seismic-Data-Visualization-System` y revisión `8569667`.*

![Proyecto descargado y levantado](parcial1/03-proyecto-descargado.png)
*Figura 1.3. Proyecto clonado y levantado localmente con Docker.*

![Vista de datos y esquema en PostgreSQL](parcial1/04-vista-datos-esquema.png)
*Figura 1.4. Consulta sobre PostgreSQL que confirma la correspondencia entre el repositorio y el artículo.*

## Segundo parcial · Artículo actualizado, álgebra relacional, normalización y propuestas

### Artículo actualizado (Sismos · Manuscrito R3)
- **Manuscrito actualizado:** Villa Vargas, J. M., & Hurtado Avilés, G. *A browser-based seismic data observatory for detecting and comparing earthquake sequences across North American catalogues* (`Seismic_CG_manuscript_R3.pdf`, revisión `7bfc8e6`) — https://github.com/gabrielhuav/Seismic_Data_Geosciences/blob/main/paper/manuscript/out/Seismic_CG_manuscript_R3.pdf
- **Repositorio de código y datos asociado:** https://github.com/gabrielhuav/Seismic_Data_Geosciences
- **Qué cambió respecto a la lectura original:**
  1. **Alcance y arquitectura:** Pasó de un almacén local en PHP/PostgreSQL para México (SSN + INEGI) a un observatorio web en navegador con búsqueda **KD-tree** para detectar y comparar secuencias sísmicas entre catálogos de Norteamérica (**SSN**, **USGS ComCat** y **NRCan**).
  2. **Esquema relacional:** Incorporó las tablas `catalogs`, `records` y `exact_membership` en el explorador SQL en memoria (`system/dist/sql-explorer.js`), permitiendo auditar cobertura por catálogo, magnitudes estandarizadas (`mww`) y grupos de copias exactas.

### Capturas del manuscrito R3 y clones por integrante

![Manuscrito actualizado R3 de Sismos](parcial2/01-manuscrito-r3.png)
*Figura 2.1. Manuscrito actualizado R3 (`Seismic_CG_manuscript_R3.pdf`, revisión `7bfc8e6`).*

![Repositorio clonado por Fernando](parcial2/02-clon-fernando.png)
*Figura 2.2. Repositorio `gabrielhuav/Seismic_Data_Geosciences` clonado y abierto en la computadora de Fernando García Verduzco (`FERVERDZ18`).*

![Repositorio clonado por José Carlos](parcial2/03-clon-jose-carlos.png)
*Figura 2.3. Repositorio `gabrielhuav/Seismic_Data_Geosciences` clonado y abierto en la computadora de José Carlos Muñoz Jaimes (`jcmj3256-collab`).*

### Álgebra relacional y consultas sobre el almacén actualizado

#### Consulta A · Filas por catálogo (Reunión externa + Agrupación)
- **Pregunta:** ¿Cuántas filas seleccionadas y cuántas filas fuente representadas tiene cada catálogo?
- **Álgebra relacional:** `γ r.catalogue_id, c.label; count(*) → selected_rows, sum(source_record_count) → represented_source_rows (ρ r (records) ⟕ r.catalogue_id = c.catalogue_id ρ c (catalogs))`
- **Operador principal:** `γ` (agrupación sobre `records`).
- **Árbol de expresión:** ![Árbol Consulta A](parcial2/arbol-asignado-a.png)
- **SQL equivalente:**
```sql
SELECT r.catalogue_id, c.label,
       COUNT(*) AS selected_rows,
       SUM(r.source_record_count) AS represented_source_rows
FROM records r
LEFT JOIN catalogs c ON r.catalogue_id = c.catalogue_id
GROUP BY r.catalogue_id, c.label
ORDER BY selected_rows DESC;
```
- **Resultado:** `ssn-mx-historical` (242,288), `usgs-mx-historical` (24,994), `usgs-na-2020-2025` (14,041) y `nrcan-ca-historical` (6,613).

![Resultado Consulta A](parcial2/04-consulta-a-filas-catalogo.png)
*Figura 2.4. Ejecución y resultado de la Consulta A en el SQL Explorer.*

#### Consulta B · Estadísticas de magnitud `mww` (Selección + Agrupación)
- **Pregunta:** ¿Cuáles son las estadísticas de magnitud y profundidad por catálogo para los sismos con `mag_type = 'mww'`?
- **Álgebra relacional:** `γ catalogue_id, mag_type; count(*) → selected_rows, sum(source_record_count) → represented_source_rows, avg(mag) → mean_magnitude, min(mag) → min_magnitude, max(mag) → max_magnitude, count(depth_km) → depths_with_km, avg(depth_km) → mean_depth_km (σ mag_type = 'mww' (records))`
- **Operador principal:** `σ` (selección sobre `records`, sin índice en `mag_type`).
- **Árbol de expresión:** ![Árbol Consulta B](parcial2/arbol-asignado-b.png)
- **SQL equivalente:**
```sql
SELECT catalogue_id, mag_type,
       COUNT(*) AS selected_rows,
       SUM(source_record_count) AS represented_source_rows,
       AVG(mag) AS mean_magnitude,
       MIN(mag) AS min_magnitude,
       MAX(mag) AS max_magnitude,
       COUNT(depth_km) AS depths_with_km,
       AVG(depth_km) AS mean_depth_km
FROM records
WHERE mag_type = 'mww'
GROUP BY catalogue_id, mag_type;
```
- **Resultado:** `usgs-mx-historical` (437 filas; media 5.44, mín. 4.5, máx. 8.2) y `usgs-na-2020-2025` (660 filas; media 5.31, mín. 4.4, máx. 8.2).

![Resultado Consulta B](parcial2/05-consulta-b-estadisticas-mww.png)
*Figura 2.5. Ejecución y resultado de la Consulta B en el SQL Explorer.*

#### Consulta C · Miembros de los grupos de copias exactas (Selección + Reunión + Proyección)
- **Pregunta:** ¿Qué miembros integran los grupos de copias exactas con más de un registro fuente (`source_record_count > 1`)?
- **Álgebra relacional:** `π exact_group_key, record_key, source_record_count, member_key, em.catalogue_id, source_event_id ((σ source_record_count > 1 (records)) ⋈ group_key = exact_group_key ∧ em.representative_key = record_key ρ em (exact_membership))`
- **Operador principal:** `⋈` (reunión entre representantes y miembros).
- **Árbol de expresión:** ![Árbol Consulta C](parcial2/arbol-asignado-c.png)
- **SQL equivalente:**
```sql
SELECT r.exact_group_key, r.record_key, r.source_record_count,
       em.member_key, em.catalogue_id, em.source_event_id
FROM records r
INNER JOIN exact_membership em
  ON group_key = r.exact_group_key
 AND em.representative_key = r.record_key
WHERE r.source_record_count > 1;
```
- **Resultado:** `0 returned rows` (34 ms) sobre la selección actual sin colapsar copias exactas.

![Resultado Consulta C](parcial2/06-consulta-c-copias-exactas.png)
*Figura 2.6. Ejecución y resultado de la Consulta C en el SQL Explorer.*

*(Nota de RelaX: La Consulta C usa únicamente selección, reunión y proyección —operadores clásicos soportados por RelaX—; las Consultas A y B añaden agregación `γ` y ordenamiento `τ` evaluados en el motor SQL del observatorio).*

### Normalización de las dimensiones y justificación del diseño

| Tabla | Llaves candidatas | Forma normal | Dependencias transitivas conservadas | Razón de la desnormalización |
| :--- | :--- | :--- | :--- | :--- |
| `catalogs` | `catalogue_id` | **BCNF** | Ninguna | Dimensión limpia sin redundancia |
| `records` | `row_no`, `record_key` | **2FN** | `catalogue_id → provider, identifier_kind`; `time → year`; `exact_group_key → source_record_count` | Filtra y agrupa en memoria sin reunir con `catalogs` ni recalcular el año |
| `exact_membership` | `member_key`; `(catalogue_id, source_event_id)` | **2FN** | `group_key → representative_key` | Identifica al representante del grupo sin otra consulta |

La base en el navegador se reconstruye en memoria por sesión y es de **solo lectura**, por lo que conservar estas dependencias no produce anomalías de actualización y agiliza el análisis.

![Análisis de normalización del esquema asignado](parcial2/07-normalizacion-esquema.png)
*Figura 2.7. Análisis de formas normales, llaves candidatas y dependencias (`practica6-8/normalizacion.md`).*

### Propuestas de mejora sobre el sistema actualizado
1. **Índices sobre `records(mag_type)` y `records(catalogue_id, year)`:** Evitar recorrido completo de tabla al filtrar por tipo de magnitud o por catálogo y año.
2. **Vista de auditoría de calidad de metadatos (`vw_calidad_catalogos`):** Exponer en una sola consulta la completitud de `mag_type` y `depth_km` por catálogo.

## Tercer parcial · Mejoras implementadas y verificadas

- **Archivo modificado:** `system/dist/sql-explorer.js` (función `createDatabase`) en el fork https://github.com/FERVERDZ18/Seismic_Data_Geosciences
- **Etiqueta (tag):** [`v1.0-mejoras-parcial3`](https://github.com/FERVERDZ18/Seismic_Data_Geosciences/releases/tag/v1.0-mejoras-parcial3)
- **Cómo se ejecuta:**
  ```sh
  git clone https://github.com/FERVERDZ18/Seismic_Data_Geosciences.git
  cd Seismic_Data_Geosciences/system/dist
  python -m http.server 8000
  # Abrir http://localhost:8000 y entrar a SQL explorer
  ```

### Mejora 1 · Índices `records_mag_type` y `records_catalogue_year`
- **Antes:** `sqlite_master` solo registraba 2 índices explícitos (`records_catalogue` y `records_year`) sobre `records`, por lo que `WHERE mag_type = 'mww'` recorría las 287,936 filas completas (`SCAN records`).
- **Después:** Se agregaron `CREATE INDEX records_mag_type ON records(mag_type);` y `CREATE INDEX records_catalogue_year ON records(catalogue_id, year);`. El plan de ejecución pasa a `SEARCH records USING INDEX records_mag_type (mag_type=?)` y la Consulta B (`WHERE mag_type = 'mww'`) se ejecuta en **2 ms** sobre 287,936 registros.

![Antes: índices y vistas originales](parcial3/01-antes-indices-vistas.png)
*Figura 3.1. Antes: `sqlite_master` muestra únicamente 2 índices explícitos sobre `records` y 0 vistas.*

![Después: nuevos índices y vista](parcial3/03-despues-indices-vistas.png)
*Figura 3.2. Después: `sqlite_master` confirma los nuevos índices `records_mag_type`, `records_catalogue_year` y la vista `vw_calidad_catalogos`.*

![Después: Consulta B acelerada en 2 ms](parcial3/05-despues-consulta-mww-indice.png)
*Figura 3.3. Después: Consulta B sobre `mag_type = 'mww'` resuelta en 2 ms con el nuevo índice.*

### Mejora 2 · Vista `vw_calidad_catalogos` para auditar completitud de metadatos
- **Antes:** Consultar `SELECT * FROM vw_calidad_catalogos;` fallaba con `no such table: vw_calidad_catalogos`, obligando a escribir agregaciones manuales repetitivas.
- **Después:** `SELECT * FROM vw_calidad_catalogos ORDER BY total_registros DESC;` devuelve en 295 ms la auditoría exacta de los 287,936 registros por catálogo:

| `catalogue_id` | `total_registros` | `sin_mag_type` | `sin_depth_km` | `% mag_type` | `% depth_km` |
| :--- | ---: | ---: | ---: | ---: | ---: |
| `ssn-mx-historical` | 242,288 | 242,288 | 0 | 0% | 100% |
| `usgs-mx-historical` | 24,994 | 2 | 24 | 99.99% | 99.9% |
| `usgs-na-2020-2025` | 14,041 | 0 | 0 | 100% | 100% |
| `nrcan-ca-historical` | 6,613 | 1 | 6,613 | 99.98% | 0% |

Estos resultados confirman de forma cuantitativa las limitaciones descritas en el manuscrito R3 (ausencia de `mag_type` en el catálogo SSN directo y profundidad sin unidad documentada en km en NRCan).

![Antes: vista inexistente](parcial3/02-antes-vista-inexistente.png)
*Figura 3.4. Antes: error `no such table: vw_calidad_catalogos` en la versión original.*

![Después: vista vw_calidad_catalogos funcionando](parcial3/04-despues-vw-calidad-catalogos.png)
*Figura 3.5. Después: vista `vw_calidad_catalogos` funcionando con el resumen de completitud de los 4 catálogos (287,936 filas totales).*

### Prácticas aplicables enlazadas
- Prácticas 2–5: https://github.com/jcmj3256-collab/Practica_2
- Prácticas 6–8 (álgebra relacional y normalización): https://github.com/jcmj3256-collab/Practica_2/tree/main/practica6-8
- Prácticas 9–12 (consultas analíticas sobre Sismos): https://github.com/jcmj3256-collab/Practica_2/blob/practica11-12/practica9-12/almacen-sismos.md
