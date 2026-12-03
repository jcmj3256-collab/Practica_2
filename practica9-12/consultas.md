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