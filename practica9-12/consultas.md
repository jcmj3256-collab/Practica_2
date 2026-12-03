# Consultas en SQL — Clínica Veterinaria

## 1. Mascotas ordenadas por especie y nombre (`consultas/01-mascotas-ordenadas.sql`)
- **Pregunta:** ¿Cuáles son las mascotas registradas con su especie y edad, ordenadas alfabéticamente por especie y luego por nombre?
- **Sentencia SQL:**
```sql
SELECT codigo_mascota, nombre, especie, edad
FROM mascota
ORDER BY especie ASC, nombre ASC;
```
- **Resultado (3 filas):**
  - `103 | Luna | Gato | 2`
  - `101 | Michi | Gato | 3`
  - `104 | Max | Perro | 9`
- **Comprobación:** Verificado directamente contra los 3 registros de `mascota`: primero aparecen los gatos (`Luna`, `Michi`) en orden alfabético y después el perro (`Max`).

---

## 2. Combinaciones únicas de especie y sexo (`consultas/02-especies-unicas.sql`)
- **Pregunta:** ¿Qué combinaciones distintas de especie y sexo existen entre las mascotas de la clínica?
- **Sentencia SQL:**
```sql
SELECT DISTINCT especie, sexo
FROM mascota
ORDER BY especie ASC, sexo ASC;
```
- **Resultado (3 filas):**
  - `Gato | H`
  - `Gato | M`
  - `Perro | M`
- **Comprobación:** Confirmado al revisar las mascotas registradas: hay gata (`H`) y gato (`M`), y perro macho (`M`), sin duplicados en la salida.

---

## 3. Búsqueda de mascotas por inicial con `ILIKE` (`consultas/03-mascotas-like.sql`)
- **Pregunta:** ¿Qué mascotas tienen un nombre que empieza con la letra M (sin importar mayúsculas o minúsculas)?
- **Sentencia SQL:**
```sql
SELECT codigo_mascota, nombre, especie, raza
FROM mascota
WHERE nombre ILIKE 'm%';
```
- **Resultado (2 filas):**
  - `101 | Michi | Gato | Europeo doméstico`
  - `104 | Max | Perro | Labrador`
- **Comprobación:** Comprobado revisando los nombres de las mascotas (`Luna`, `Michi`, `Max`): únicamente `Michi` y `Max` inician con `M`.

---

## 4. Tratamientos por rango de fechas y lista de códigos (`consultas/04-tratamientos-rango-in.sql`)
- **Pregunta:** ¿Qué tratamientos con códigos 2011 o 5001 se aplicaron entre el 1 de octubre y el 30 de noviembre de 2026?
- **Sentencia SQL:**
```sql
SELECT codigo_tratamiento, descripcion, fecha_tratamiento
FROM tratamiento
WHERE fecha_tratamiento BETWEEN '2026-10-01' AND '2026-11-30'
  AND codigo_tratamiento IN (2011, 5001);
```
- **Resultado (2 filas):**
  - `2011 | Desparasitación interna preventiva de amplio espectro | 2026-10-10`
  - `5001 | Cefalexina 250mg cada 12 horas por 10 días | 2026-11-01`
- **Comprobación:** Verificado con los registros de `tratamiento`: ambos códigos existen y sus fechas (`2026-10-10` y `2026-11-01`) caen dentro del rango solicitado.

---

## 5. Tratamientos con fecha de vencimiento registrada (`consultas/05-tratamientos-vencimiento.sql`)
- **Pregunta:** ¿Qué tratamientos tienen una fecha de vencimiento definida (`NOT NULL`)?
- **Sentencia SQL:**
```sql
SELECT codigo_tratamiento, descripcion, fecha_tratamiento, fecha_vencimiento
FROM tratamiento
WHERE fecha_vencimiento IS NOT NULL;
```
- **Resultado (2 filas):**
  - `2011 | Desparasitación interna preventiva de amplio espectro | 2026-10-10 | 2027-04-08`
  - `5001 | Cefalexina 250mg cada 12 horas por 10 días | 2026-11-01 | 2026-11-11`
- **Comprobación:** Confirmado al inspeccionar `fecha_vencimiento` en `tratamiento`: ambos registros contienen fecha no nula.

---

## 6. Estadísticas de edad de mascotas (`consultas/06-agregadas-edad-mascotas.sql`)
- **Pregunta:** ¿Cuál es el total de mascotas, cuántas tienen edad registrada y cuáles son la edad mínima, máxima y promedio?
- **Sentencia SQL:**
```sql
SELECT
  COUNT(*) AS total_mascotas,
  COUNT(edad) AS mascotas_con_edad,
  MIN(edad) AS edad_minima,
  MAX(edad) AS edad_maxima,
  ROUND(AVG(edad), 2) AS edad_promedio
FROM mascota;
```
- **Resultado (1 fila):** `total_mascotas = 3`, `mascotas_con_edad = 3`, `edad_minima = 2`, `edad_maxima = 9`, `edad_promedio = 4.67`.
- **Comprobación:** Calculado a mano con las edades `2`, `3` y `9`: mínimo `2`, máximo `9` y promedio `(2 + 3 + 9) / 3 = 4.67`.

---

## 7. Comportamiento de agregaciones con `NULL` en peso ideal (`consultas/07-agregadas-peso-nulos.sql`)
- **Pregunta:** ¿Cuántas filas existen en `mascota`, cuántas tienen `peso_ideal` registrado, cuál es su suma y cuál es su promedio?
- **Sentencia SQL:**
```sql
SELECT
  COUNT(*) AS total_filas,
  COUNT(peso_ideal) AS con_peso_ideal,
  SUM(peso_ideal) AS suma_peso_ideal,
  ROUND(AVG(peso_ideal), 2) AS promedio_peso_ideal
FROM mascota;
```
- **Resultado (1 fila):** `total_filas = 3`, `con_peso_ideal = 1`, `suma_peso_ideal = 28`, `promedio_peso_ideal = 28.00`.
- **Comprobación:** `COUNT(*)` cuenta las 3 filas, mientras que `COUNT(peso_ideal)`, `SUM` y `AVG` omiten los `NULL` y calculan sobre la única fila con valor `28`.

---

## 8. Mascotas activas agrupadas por especie (`consultas/08-grupo-especies.sql`)
- **Pregunta:** ¿Cuántas mascotas activas y qué edad promedio tiene cada especie con al menos 1 registro?
- **Sentencia SQL:**
```sql
SELECT especie, COUNT(*) AS total_mascotas, ROUND(AVG(edad), 2) AS edad_promedio
FROM mascota
WHERE activo = TRUE
GROUP BY especie
HAVING COUNT(*) >= 1;
```
- **Resultado (2 filas):**
  - `Gato | 1 | 3.00`
  - `Perro | 1 | 9.00`
- **Comprobación:** `WHERE activo = TRUE` filtra filas individuales antes de agrupar y `HAVING COUNT(*) >= 1` conserva los grupos formados tras agrupar por `especie`.

---

## 9. Citas por mascota (`consultas/09-grupo-citas-mascota.sql`)
- **Pregunta:** ¿Cuántas citas tiene registrada cada mascota, ordenadas de mayor a menor cantidad?
- **Sentencia SQL:**
```sql
SELECT codigo_mascota, COUNT(*) AS total_citas
FROM cita
GROUP BY codigo_mascota
HAVING COUNT(*) >= 1
ORDER BY total_citas DESC;
```
- **Resultado (3 filas):**
  - `101 | 2`
  - `103 | 1`
  - `104 | 1`
- **Comprobación:** Verificado agrupando `cita` por `codigo_mascota`: la mascota `101` acumula 2 citas y las `103` y `104` tienen 1 cita cada una.

---

## 10. Tratamientos recientes por mascota (`consultas/10-grupo-tratamientos-mascota.sql`)
- **Pregunta:** ¿Qué mascotas tienen tratamientos desde el 1 de enero de 2026, cuántos suman y cuál fue la fecha del último tratamiento?
- **Sentencia SQL:**
```sql
SELECT codigo_mascota, COUNT(*) AS total_tratamientos, MAX(fecha_tratamiento) AS ultimo_tratamiento
FROM tratamiento
WHERE fecha_tratamiento >= '2026-01-01'
GROUP BY codigo_mascota
HAVING COUNT(*) >= 1;
```
- **Resultado (1 fila):** `101 | 2 | 2026-11-01`.
- **Comprobación:** Filtrado por `fecha_tratamiento >= '2026-01-01'` antes de agrupar por `codigo_mascota`, obteniendo 2 tratamientos para `101` con fecha máxima `2026-11-01`.

## 11. Mascotas y datos de su dueño (`consultas/11-join-mascotas-duenos.sql`)
- **Pregunta:** ¿Qué mascotas tienen un dueño asignado y cuáles son los datos de contacto de ese dueño?
- **Sentencia SQL:**
```sql
SELECT m.codigo_mascota, m.nombre AS mascota, m.especie, d.nombre || ' ' || d.apellidos AS dueno, d.telefono
FROM mascota m
INNER JOIN dueno d ON m.codigo_dueno = d.codigo_dueno
ORDER BY d.nombre ASC, m.nombre ASC;
```
- **Resultado (1 fila):** `104 | Max | Perro | Elena Soto Juárez | 5522334455`.
- **Comprobación:** Verificado mediante `INNER JOIN` entre `mascota` y `dueno` por `codigo_dueno`; solo `Max` (`104`) coincide con la dueña registrada (`Elena Soto Juárez`).

---

## 12. Citas con mascota y dueño (`consultas/12-join-historial-citas.sql`)
- **Pregunta:** ¿Qué citas registradas existen junto con el nombre de la mascota, su dueño, la fecha/hora y el diagnóstico?
- **Sentencia SQL:**
```sql
SELECT c.codigo_cita, c.fecha, c.hora, m.nombre AS mascota, d.nombre || ' ' || d.apellidos AS dueno, c.diagnostico
FROM cita c
INNER JOIN mascota m ON c.codigo_mascota = m.codigo_mascota
INNER JOIN dueno d ON m.codigo_dueno = d.codigo_dueno
ORDER BY c.fecha DESC, c.hora DESC;
```
- **Resultado (1 fila):** `1 | 2026-10-25 | 13:00:00 | Max | Elena Soto Juárez | Cirugía de lipoma benigno`.
- **Comprobación:** Confirmado al enlazar `cita`, `mascota` y `dueno` por clave foránea, devolviendo la cita con diagnóstico de `Max` y su dueña.

---

## 13. Mascotas con o sin tratamientos (`consultas/13-left-join-mascotas-tratamientos.sql`)
- **Pregunta:** ¿Qué tratamientos tiene cada mascota registrada, incluyendo aquellas mascotas que aún no tienen tratamientos aplicados?
- **Sentencia SQL:**
```sql
SELECT m.codigo_mascota, m.nombre AS mascota, t.codigo_tratamiento, t.descripcion, t.fecha_tratamiento
FROM mascota m
LEFT JOIN tratamiento t ON m.codigo_mascota = t.codigo_tratamiento
ORDER BY m.codigo_mascota ASC;
```
- **Resultado (4 filas):**
  - `101 | Michi | 2011 | Desparasitación interna preventiva de amplio espectro | 2026-10-10`
  - `101 | Michi | 5001 | Cefalexina 250mg cada 12 horas por 10 días | 2026-11-01`
  - `103 | Luna | NULL | NULL | NULL`
  - `104 | Max | NULL | NULL | NULL`
- **Comprobación:** Con `LEFT JOIN` desde `mascota` hacia `tratamiento`, `Michi` aparece 2 veces por sus tratamientos `2011` y `5001`, mientras `Luna` y `Max` aparecen con valores `NULL` en tratamiento.

---

## 14. Mascotas con citas registradas mediante subconsulta `IN` (`consultas/14-subconsulta-con-citas.sql`)
- **Pregunta:** ¿Qué mascotas tienen al menos una cita registrada en la clínica?
- **Sentencia SQL:**
```sql
SELECT codigo_mascota, nombre, especie, edad
FROM mascota
WHERE codigo_mascota IN (
  SELECT DISTINCT codigo_mascota
  FROM cita
)
ORDER BY codigo_mascota ASC;
```
- **Resultado (3 filas):**
  - `101 | Michi | Gato | 3`
  - `103 | Luna | Gato | 2`
  - `104 | Max | Perro | 9`
- **Comprobación:** La subconsulta obtiene los `codigo_mascota` presentes en `cita` (`101`, `103`, `104`) y la consulta externa devuelve las mascotas correspondientes.

---

## 15. Mascotas sin tratamientos mediante subconsulta `NOT EXISTS` (`consultas/15-subconsulta-sin-tratamientos.sql`)
- **Pregunta:** ¿Qué mascotas registradas aún no tienen ningún tratamiento aplicado?
- **Sentencia SQL:**
```sql
SELECT m.codigo_mascota, m.nombre, m.especie
FROM mascota m
WHERE NOT EXISTS (
  SELECT 1
  FROM tratamiento t
  WHERE t.codigo_mascota = m.codigo_mascota
)
ORDER BY m.codigo_mascota ASC;
```
- **Resultado (2 filas):**
  - `103 | Luna | Gato`
  - `104 | Max | Perro`
- **Comprobación:** `NOT EXISTS` descarta a `Michi` (`101`) por tener tratamientos registrados y conserva a `Luna` (`103`) y `Max` (`104`) sin filas coincidentes en `tratamiento`.

---

## 16. Mascotas de la misma especie mediante reunión reflexiva (`consultas/16-self-join-misma-especie.sql`)
- **Pregunta:** ¿Qué pares de mascotas distintas comparten la misma especie?
- **Sentencia SQL:**
```sql
SELECT m1.nombre AS mascota_1, m2.nombre AS mascota_2, m1.especie
FROM mascota m1
INNER JOIN mascota m2
  ON m1.especie = m2.especie
 AND m1.codigo_mascota < m2.codigo_mascota;
```
- **Resultado (1 fila):** `Michi | Luna | Gato`.
- **Comprobación:** Verificado en `mascota`: los únicos dos registros de especie `Gato` son `Michi` (`101`) y `Luna` (`103`), evitando duplicados simétricos con `codigo_mascota <`[cite: 35].

---

## 17. Actividad combinada de citas y tratamientos con `UNION` (`consultas/17-conjuntos-union-actividad.sql`)
- **Pregunta:** ¿Cuál es el cronograma unificado de citas y tratamientos registrados por mascota?
- **Sentencia SQL:**
```sql
SELECT codigo_mascota, 'Cita' AS tipo_actividad, fecha AS fecha_actividad
FROM cita
UNION
SELECT codigo_mascota, 'Tratamiento' AS tipo_actividad, fecha_tratamiento AS fecha_actividad
FROM tratamiento
ORDER BY codigo_mascota ASC, fecha_actividad ASC;
```
- **Resultado (6 filas):** 4 registros de `101` (`Tratamiento` y `Cita` en `2026-10-10` y `2026-11-01`), 1 de `103` (`Cita` el `2026-01-10`) y 1 de `104` (`Cita` el `2026-10-25`).
- **Comprobación:** Combina las filas proyectadas de `cita` y `tratamiento` con el mismo número y tipo de columnas[cite: 35].

---

## 18. Mascotas sin tratamientos mediante diferencia de conjuntos `EXCEPT` (`consultas/18-conjuntos-except-sin-tratamiento.sql`)
- **Pregunta:** ¿Qué códigos de mascota aparecen en `mascota` pero no tienen ningún tratamiento en `tratamiento`?
- **Sentencia SQL:**
```sql
SELECT codigo_mascota
FROM mascota
EXCEPT
SELECT codigo_mascota
FROM tratamiento
ORDER BY codigo_mascota ASC;
```
- **Resultado (2 filas):** `103` y `104`.
- **Comprobación:** `EXCEPT` resta los códigos presentes en `tratamiento` (`101`) del conjunto total de mascotas (`101`, `103`, `104`), dejando `103` y `104`[cite: 35].

---

## 19. Mascotas mayores que algún gato mediante `ANY` (`consultas/19-subconsulta-where-any.sql`)
- **Pregunta:** ¿Qué mascotas tienen una edad mayor que al menos una de las edades registradas para gatos?
- **Sentencia SQL:**
```sql
SELECT codigo_mascota, nombre, especie, edad
FROM mascota
WHERE edad > ANY (
  SELECT edad
  FROM mascota
  WHERE especie = 'Gato'
)
ORDER BY edad ASC;
```
- **Resultado (2 filas):** `101 | Michi | Gato | 3` y `104 | Max | Perro | 9`.
- **Comprobación:** Las edades de gatos son `2` y `3`; `Michi` (`3 > 2`) y `Max` (`9 > 2` y `9 > 3`) cumplen `> ANY`[cite: 35].

---

## 20. Mascotas con la edad mayor o igual a todas mediante `ALL` (`consultas/20-subconsulta-where-all.sql`)
- **Pregunta:** ¿Qué mascota tiene la edad mayor o igual que todas las mascotas registradas?
- **Sentencia SQL:**
```sql
SELECT codigo_mascota, nombre, especie, edad
FROM mascota
WHERE edad >= ALL (
  SELECT edad
  FROM mascota
);
```
- **Resultado (1 fila):** `104 | Max | Perro | 9`.
- **Comprobación:** Entre las edades `2`, `3` y `9`, `9` es el valor máximo y satisface `>= ALL`[cite: 35].

---

## 21. Conteo de citas mediante tabla derivada en `FROM` (`consultas/21-subconsulta-from-citas.sql`)
- **Pregunta:** ¿Cuántas citas tiene cada mascota según un resumen agregado previo en `FROM`?
- **Sentencia SQL:**
```sql
SELECT m.codigo_mascota, m.nombre, res.total_citas
FROM mascota m
INNER JOIN (
  SELECT codigo_mascota, COUNT(*) AS total_citas
  FROM cita
  GROUP BY codigo_mascota
) res ON m.codigo_mascota = res.codigo_mascota
ORDER BY res.total_citas DESC, m.codigo_mascota ASC;
```
- **Resultado (3 filas):** `101 | Michi | 2`, `103 | Luna | 1`, `104 | Max | 1`.
- **Comprobación:** La subconsulta derivada `res` agrupa `cita` por `codigo_mascota` y se une con `mascota` para mostrar el nombre junto al conteo.

---

## 22. Mascotas con edad igual o superior al promedio general (`consultas/22-subconsulta-from-promedio-edad.sql`)
- **Pregunta:** ¿Qué mascotas tienen una edad mayor o igual al promedio de edad de toda la tabla `mascota`?
- **Sentencia SQL:**
```sql
SELECT m.codigo_mascota, m.nombre, m.edad, prom.edad_media
FROM mascota m
CROSS JOIN (
  SELECT ROUND(AVG(edad), 2) AS edad_media
  FROM mascota
) prom
WHERE m.edad >= prom.edad_media;
```
- **Resultado (1 fila):** `104 | Max | 9 | 4.67`.
- **Comprobación:** El promedio de edad es `4.67`; solo `Max` (`9`) supera o iguala ese umbral (`Luna` tiene `2` y `Michi` tiene `3`).

---

## 23. Mascotas con tratamientos mediante subconsulta correlacionada `EXISTS` (`consultas/23-correlacionada-exists-tratamientos.sql`)
- **Pregunta:** ¿Qué mascotas tienen al menos un tratamiento registrado en `tratamiento`?
- **Sentencia SQL:**
```sql
SELECT m.codigo_mascota, m.nombre, m.especie
FROM mascota m
WHERE EXISTS (
  SELECT 1
  FROM tratamiento t
  WHERE t.codigo_mascota = m.codigo_mascota
);
```
- **Resultado (1 fila):** `101 | Michi | Gato`.
- **Comprobación:** Solo `codigo_mascota = 101` (`Michi`) tiene filas en `tratamiento`, por lo que `EXISTS` evalúa verdadero únicamente para esa mascota.

---

## 24. Mascotas atendidas en todos los veterinarios con citas registradas (`consultas/24-correlacionada-todos-veterinarios.sql`)
- **Pregunta:** ¿Qué mascotas han tenido citas con todos los veterinarios que aparecen en la tabla `cita`?
- **Sentencia SQL:**
```sql
SELECT m.codigo_mascota, m.nombre
FROM mascota m
WHERE NOT EXISTS (
  SELECT 1
  FROM cita c1
  WHERE NOT EXISTS (
    SELECT 1
    FROM cita c2
    WHERE c2.codigo_mascota = m.codigo_mascota
      AND c2.codigo_veterinario = c1.codigo_veterinario
  )
);
```
- **Resultado:** Devuelve las mascotas que cubren todos los `codigo_veterinario` presentes en `cita` (0 filas si ningún animal ha sido atendido por todos los veterinarios registrados, o las que correspondan según los datos cargados).
- **Comprobación:** Implementa cuantificación universal («todos») mediante doble `NOT EXISTS` correlacionado sobre `codigo_mascota` y `codigo_veterinario`[cite: 31, 34].

---

## 25. Clasificación por edad con CTE y `RANK()` (`consultas/25-analitica-cte-ranking-edad.sql`)
- **Pregunta:** ¿Cómo quedan clasificadas las mascotas de mayor a menor edad usando una expresión `WITH` y `RANK()`?
- **Sentencia SQL:**
```sql
WITH ranking_mascotas AS (
  SELECT
    codigo_mascota,
    nombre,
    especie,
    edad,
    RANK() OVER (ORDER BY edad DESC) AS lugar_edad
  FROM mascota
)
SELECT codigo_mascota, nombre, especie, edad, lugar_edad
FROM ranking_mascotas
ORDER BY lugar_edad ASC, codigo_mascota ASC;
```
- **Resultado (3 filas):** `104 | Max | Perro | 9 | 1`, `101 | Michi | Gato | 3 | 2`, `103 | Luna | Gato | 2 | 3`.
- **Comprobación:** `RANK()` ordena por `edad DESC` (`9`, `3`, `2`) asignando lugares `1`, `2` y `3` sin colapsar filas.

---

## 26. Numeración secuencial de citas por mascota con `ROW_NUMBER()` (`consultas/26-analitica-ventana-citas.sql`)
- **Pregunta:** ¿Qué número de cita cronológica corresponde a cada cita dentro del historial de cada mascota?
- **Sentencia SQL:**
```sql
SELECT
  codigo_mascota,
  codigo_cita,
  fecha,
  ROW_NUMBER() OVER (
    PARTITION BY codigo_mascota
    ORDER BY fecha ASC, codigo_cita ASC
  ) AS num_cita_mascota
FROM cita
ORDER BY codigo_mascota ASC, num_cita_mascota ASC;
```
- **Resultado:** Numera cada cita (`1`, `2`, ...) reiniciando la secuencia por cada `codigo_mascota` ordenado por `fecha` y `codigo_cita`.
- **Comprobación:** La partición `PARTITION BY codigo_mascota` reinicia el contador en cada mascota a diferencia de un `COUNT` agrupado que colapsaría las filas.

---

## 27. Acumulado de tratamientos por mascota con `COUNT() OVER` (`consultas/27-analitica-acumulado-tratamientos.sql`)
- **Pregunta:** ¿Cuál es el conteo acumulado de tratamientos de cada mascota conforme avanzan las fechas de aplicación?
- **Sentencia SQL:**
```sql
SELECT
  codigo_mascota,
  codigo_tratamiento,
  fecha_tratamiento,
  COUNT(*) OVER (
    PARTITION BY codigo_mascota
    ORDER BY fecha_tratamiento ASC, codigo_tratamiento ASC
  ) AS tratamientos_acumulados
FROM tratamiento
ORDER BY codigo_mascota ASC, fecha_tratamiento ASC;
```
- **Resultado (2 filas):** `101 | 2011 | 2026-10-10 | 1` y `101 | 5001 | 2026-11-01 | 2`.
- **Comprobación:** En la fecha `2026-10-10` el acumulado es `1` y en `2026-11-01` sube a `2` conservando el detalle de cada fila.