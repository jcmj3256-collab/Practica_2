# Consultas en SQL — Práctica 10 (proyecto propio: Clínica Veterinaria)

Las sentencias están también en `consultas/` para que el contenedor las ejecute. Los resultados son los que devolvió la base completa de las Prácticas 6–8 (PostgreSQL); cuando son largos se muestran las primeras filas y el total.

| Tema | Consultas |
|---|---|
| Proyección, duplicados y orden | 01, 02 |
| Condiciones | 03, 04, 05 |
| Funciones agregadas | 06, 07 |
| Agrupación | 08, 09, 10 |
| Reunión interna | 11 |
| Reunión externa | 12 |
| Reunión de una tabla consigo misma | 13 |
| Reunión de tres o más tablas | 14 |
| Operaciones de conjuntos | 15, 16 |

Las consultas con subconsultas (WHERE, FROM, correlacionadas) y las analíticas (WITH y ventanas) corresponden a la Práctica 11 y están en su propio archivo.

## Consulta 01 · Proyección, duplicados y orden

**Pregunta:** ¿Qué combinaciones de especie y sexo existen entre las mascotas, ordenadas por especie y, dentro de ella, por sexo descendente?

**Sentencia** (`consultas/01-distinct-orden.sql`):
```sql
SELECT DISTINCT especie, sexo
FROM mascota
ORDER BY especie, sexo DESC;
```

**Resultado:** 5 filas.

| especie | sexo |
|---|---|
| Conejo | H |
| Gato | M |
| Gato | H |
| Perro | M |
| Perro | H |

**Comprobación:** se contrastó con el mismo número de combinaciones con GROUP BY (que también colapsa repetidos); sin DISTINCT saldrían 405 filas, una por mascota. La verificación da 5 filas, igual que la consulta.

## Consulta 02 · Proyección, duplicados y orden

**Pregunta:** ¿Cómo quedan los veterinarios ordenados con los cirujanos primero, dentro de ellos por más cirugías y, a igualdad, por apellido?

**Sentencia** (`consultas/02-orden-varias-columnas.sql`):
```sql
SELECT codigo_veterinario, nombre, apellidos, es_cirujano, num_cirugias
FROM veterinario
ORDER BY es_cirujano DESC, num_cirugias DESC NULLS LAST, apellidos;
```

**Resultado:** 22 filas (primeras 8).

| codigo_veterinario | nombre | apellidos | es_cirujano | num_cirugias |
|---|---|---|---|---|
| 1 | Iván | Vázquez Pérez | t | 271 |
| 19 | Ricardo | Ortiz Martínez | t | 226 |
| 15 | Iván | López Mendoza | t | 147 |
| 6 | Valeria | Morales Morales | t | 99 |
| 11 | Renata | Morales Aguilar | t | 40 |
| 13 | Sergio | Ruiz Ramírez | t | 2 |
| 14 | Sergio | Aguilar Flores | f | NULL |
| 7 | Ricardo | Aguilar Ramírez | f | NULL |
| … | … | … | … | … |

**Comprobación:** se contrastó con que salen todos los veterinarios registrados y que los 6 cirujanos aparecen al inicio (los demás tienen num_cirugias en null, que NULLS LAST manda al final). La verificación da 22 filas, igual que la consulta.

## Consulta 03 · Condiciones: LIKE

**Pregunta:** ¿Qué dueños tienen «Cruz» en alguno de sus apellidos?

**Sentencia** (`consultas/03-like.sql`):
```sql
SELECT codigo_dueno, nombre, apellidos
FROM dueno
WHERE apellidos LIKE '%Cruz%'
ORDER BY apellidos, nombre;
```

**Resultado:** 15 filas (primeras 8).

| codigo_dueno | nombre | apellidos |
|---|---|---|
| 148 | Carlos | Cruz Aguilar |
| 183 | Valeria | Cruz Castillo |
| 66 | Daniela | Cruz Díaz |
| 102 | Iván | Cruz González |
| 113 | Natalia | Cruz Gómez |
| 49 | Fernanda | Cruz Jiménez |
| 185 | Paola | Cruz Mendoza |
| 173 | Pablo | Cruz Torres |
| … | … | … |

**Comprobación:** se contrastó con el mismo conteo con POSITION, que busca el texto sin usar comodines. La verificación da 15 filas, igual que la consulta.

## Consulta 04 · Condiciones: BETWEEN e IN

**Pregunta:** ¿Qué citas del último trimestre de 2026 tuvieron diagnóstico de otitis leve o de gastroenteritis?

**Sentencia** (`consultas/04-between-in.sql`):
```sql
SELECT codigo_mascota, codigo_cita, fecha, diagnostico
FROM cita
WHERE fecha BETWEEN '2026-10-01' AND '2026-12-31'
  AND diagnostico IN ('Otitis leve', 'Gastroenteritis')
ORDER BY fecha, codigo_mascota;
```

**Resultado:** 17 filas (primeras 8).

| codigo_mascota | codigo_cita | fecha | diagnostico |
|---|---|---|---|
| 253 | 1 | 2026-10-08 | Otitis leve |
| 126 | 2 | 2026-10-09 | Otitis leve |
| 189 | 1 | 2026-10-11 | Otitis leve |
| 393 | 1 | 2026-10-11 | Gastroenteritis |
| 293 | 1 | 2026-10-12 | Otitis leve |
| 329 | 2 | 2026-10-13 | Gastroenteritis |
| 25 | 1 | 2026-10-15 | Gastroenteritis |
| 9 | 1 | 2026-10-18 | Gastroenteritis |
| … | … | … | … |

**Comprobación:** se contrastó con el mismo conteo con comparaciones explícitas: BETWEEN incluye ambos extremos e IN equivale a varios OR. La verificación da 17 filas, igual que la consulta.

## Consulta 05 · Condiciones: manejo de NULL

**Pregunta:** ¿Qué mascotas no tienen la edad registrada?

**Sentencia** (`consultas/05-nulos.sql`):
```sql
SELECT codigo_mascota, nombre, especie
FROM mascota
WHERE edad IS NULL
ORDER BY codigo_mascota;
```

**Resultado:** 5 filas.

| codigo_mascota | nombre | especie |
|---|---|---|
| 401 | Luna | Perro |
| 402 | Michi | Gato |
| 403 | Rocco | Perro |
| 404 | Nube | Conejo |
| 405 | Toby | Perro |

**Comprobación:** se contrastó con COUNT(*) − COUNT(edad), porque COUNT(columna) no cuenta los nulos. La verificación da 5 filas, igual que la consulta.

**Con WHERE edad = NULL:** 0 (frente a 5).

`= NULL` nunca es verdadero, así que esa versión no devolvería nada; por eso se usa `IS NULL`.

## Consulta 06 · Funciones agregadas

**Pregunta:** ¿Cuántas mascotas hay, de cuántas se conoce la edad y cuál es la edad promedio, mínima y máxima?

**Sentencia** (`consultas/06-agregadas-mascota.sql`):
```sql
SELECT COUNT(*)              AS mascotas,
       COUNT(edad)           AS con_edad,
       COUNT(peso_ideal)     AS con_peso_ideal,
       ROUND(AVG(edad), 2)   AS edad_promedio,
       MIN(edad)             AS edad_minima,
       MAX(edad)             AS edad_maxima
FROM mascota;
```

**Resultado:** 1 fila.

| mascotas | con_edad | con_peso_ideal | edad_promedio | edad_minima | edad_maxima |
|---|---|---|---|---|---|
| 405 | 400 | 200 | 9.19 | 0 | 18 |

**Comprobación:** se contrastó con el promedio como SUM ÷ COUNT(edad); coincide porque AVG divide solo entre las filas con edad (no entre todas). La verificación da 9.19, el mismo valor de la columna `edad_promedio`.

**Promedio erróneo SUM(edad) ÷ COUNT(*):** 9.08 (frente a 9.19).

AVG, SUM, MIN y MAX ignoran los nulos y COUNT(columna) no los cuenta; solo COUNT(*) cuenta todas las filas.

## Consulta 07 · Funciones agregadas

**Pregunta:** ¿Cuántas cirugías han hecho en total los veterinarios y cuántas por cirujano, como mínimo, máximo y en promedio?

**Sentencia** (`consultas/07-agregadas-cirugias.sql`):
```sql
SELECT COUNT(*)                 AS veterinarios,
       COUNT(num_cirugias)      AS con_cirugias,
       SUM(num_cirugias)        AS total_cirugias,
       MIN(num_cirugias)        AS minimo,
       MAX(num_cirugias)        AS maximo,
       ROUND(AVG(num_cirugias), 1) AS promedio
FROM veterinario;
```

**Resultado:** 1 fila.

| veterinarios | con_cirugias | total_cirugias | minimo | maximo | promedio |
|---|---|---|---|---|---|
| 22 | 6 | 785 | 2 | 271 | 130.8 |

**Comprobación:** se contrastó con la suma restringida a es_cirujano = true; coincide porque solo los cirujanos tienen num_cirugias. La verificación da 785, el mismo valor de la columna `total_cirugias`.

El promedio es por cirujano y no por veterinario, porque los 16 que no operan tienen null y quedan fuera.

## Consulta 08 · Agrupación: HAVING

**Pregunta:** ¿Qué veterinarios han atendido más de 40 citas y cuántas?

**Sentencia** (`consultas/08-having.sql`):
```sql
SELECT codigo_veterinario, COUNT(*) AS citas
FROM cita
GROUP BY codigo_veterinario
HAVING COUNT(*) > 40
ORDER BY citas DESC, codigo_veterinario;
```

**Resultado:** 11 filas (primeras 8).

| codigo_veterinario | citas |
|---|---|
| 13 | 53 |
| 5 | 48 |
| 20 | 48 |
| 15 | 45 |
| 10 | 44 |
| 16 | 42 |
| 17 | 42 |
| 3 | 41 |
| … | … |

**Comprobación:** se contrastó con el mismo número de veterinarios con un conteo por subconsulta, veterinario por veterinario. La verificación da 11 filas, igual que la consulta.

La condición usa el resultado de COUNT, que no existe antes de agrupar; por eso va en HAVING y no en WHERE.

## Consulta 09 · Agrupación: WHERE contra HAVING

**Pregunta:** Entre las mascotas de más de 3 años, ¿qué especies tienen más de 10 y cuál es su edad promedio?

**Sentencia** (`consultas/09-where-vs-having.sql`):
```sql
SELECT especie, COUNT(*) AS mascotas, ROUND(AVG(edad), 1) AS edad_promedio
FROM mascota
WHERE edad > 3
GROUP BY especie
HAVING COUNT(*) > 10
ORDER BY especie;
```

**Resultado:** 2 filas.

| especie | mascotas | edad_promedio |
|---|---|---|
| Gato | 160 | 10.9 |
| Perro | 157 | 11.5 |

**Comprobación:** se contrastó con el mismo número de especies con una subconsulta correlacionada. La verificación da 2 filas, igual que la consulta.

WHERE descarta mascotas antes de agrupar (edad > 3) y HAVING descarta grupos después (más de 10); el conejo cae en la primera.

## Consulta 10 · Agrupación: GROUP BY con filtro previo

**Pregunta:** En el segundo semestre de 2026, ¿qué diagnósticos se repitieron al menos 30 veces?

**Sentencia** (`consultas/10-group-semestre.sql`):
```sql
SELECT diagnostico, COUNT(*) AS citas
FROM cita
WHERE diagnostico IS NOT NULL
  AND fecha >= '2026-07-01'
GROUP BY diagnostico
HAVING COUNT(*) >= 30
ORDER BY citas DESC, diagnostico;
```

**Resultado:** 4 filas.

| diagnostico | citas |
|---|---|
| Desparasitación al día | 42 |
| Gastroenteritis | 36 |
| Revisión general sin hallazgos | 35 |
| Dermatitis alérgica | 34 |

**Comprobación:** se contrastó con el mismo número de diagnósticos con una subconsulta correlacionada. La verificación da 4 filas, igual que la consulta.

El filtro de fecha y el de nulos van en WHERE porque dependen de cada fila; el umbral de 30 va en HAVING porque depende del grupo.

## Consulta 11 · Reunión interna

**Pregunta:** ¿Qué citas han tenido los gatos? Muestre el nombre del gato, la fecha y el diagnóstico.

**Sentencia** (`consultas/11-join-interna.sql`):
```sql
SELECT m.nombre AS mascota, c.codigo_cita, c.fecha, c.diagnostico
FROM mascota m
JOIN cita c ON c.codigo_mascota = m.codigo_mascota
WHERE m.especie = 'Gato'
ORDER BY c.fecha, m.nombre;
```

**Resultado:** 418 filas (primeras 8).

| mascota | codigo_cita | fecha | diagnostico |
|---|---|---|---|
| Hannah | 2 | 2026-01-06 | Revisión general sin hallazgos |
| Leonard "Lenny" | 1 | 2026-01-06 | Dermatitis alérgica |
| Paloma | 3 | 2026-01-06 | NULL |
| Sammy | 1 | 2026-01-06 | Gastroenteritis |
| Yayoi | 3 | 2026-01-06 | Gastroenteritis |
| Julie | 3 | 2026-01-10 | Herida superficial |
| Flame | 3 | 2026-01-12 | Desparasitación al día |
| Georgie | 2 | 2026-01-12 | Gastroenteritis |
| … | … | … | … |

**Comprobación:** se contrastó con el mismo número de citas con IN en lugar de reunión. La verificación da 418 filas, igual que la consulta.

## Consulta 12 · Reunión externa

**Pregunta:** ¿Cuántas mascotas tiene cada dueño, incluyendo los dueños que no tienen ninguna?

**Sentencia** (`consultas/12-join-externa.sql`):
```sql
SELECT d.codigo_dueno, d.nombre, d.apellidos, COUNT(m.codigo_mascota) AS mascotas
FROM dueno d
LEFT JOIN mascota m ON m.codigo_dueno = d.codigo_dueno
GROUP BY d.codigo_dueno, d.nombre, d.apellidos
ORDER BY mascotas DESC, d.codigo_dueno;
```

**Resultado:** 203 filas (primeras 8).

| codigo_dueno | nombre | apellidos | mascotas |
|---|---|---|---|
| 154 | Jorge | Ortiz Díaz | 7 |
| 60 | Iván | Ortiz Hernández | 6 |
| 88 | Andrés | Torres Martínez | 6 |
| 173 | Pablo | Cruz Torres | 6 |
| 41 | Óscar | Vázquez González | 5 |
| 44 | Jorge | Castillo Díaz | 5 |
| 99 | Ricardo | González González | 5 |
| 131 | Sergio | Flores Vázquez | 5 |
| … | … | … | … |

**Comprobación:** se contrastó con que sale una fila por cada dueño registrado y que la suma de la columna mascotas es 405, el total de mascotas. La verificación da 203 filas, igual que la consulta.

**Con JOIN interno:** 176 (frente a 203).

Aquí la reunión interna perdería a los dueños sin mascota; la externa los conserva con 0. Se cuenta `m.codigo_mascota` y no `*`, porque `COUNT(*)` contaría 1 en esas filas.

## Consulta 13 · Reunión de una tabla consigo misma

**Pregunta:** ¿Qué parejas de mascotas pertenecen al mismo dueño?

**Sentencia** (`consultas/13-autoreunion.sql`):
```sql
SELECT a.codigo_dueno, a.nombre AS mascota_1, b.nombre AS mascota_2
FROM mascota a
JOIN mascota b
  ON a.codigo_dueno = b.codigo_dueno
 AND a.codigo_mascota < b.codigo_mascota
ORDER BY a.codigo_dueno, a.codigo_mascota, b.codigo_mascota;
```

**Resultado:** 403 filas (primeras 8).

| codigo_dueno | mascota_1 | mascota_2 |
|---|---|---|
| 1 | Baby Beth | Meep |
| 3 | Aspyn | Mia |
| 4 | Copper | Leah |
| 5 | Maple | Oliver |
| 7 | Joey | Rosie |
| 7 | Joey | Bengal |
| 7 | Joey | Wren |
| 7 | Rosie | Bengal |
| … | … | … |

**Comprobación:** se contrastó con la fórmula n(n−1)/2 de parejas por dueño, sumada sobre todos los dueños. La verificación da 403 filas, igual que la consulta.

La condición `a.codigo_mascota < b.codigo_mascota` evita emparejar una mascota consigo misma y repetir la pareja al revés.

## Consulta 14 · Reunión de tres o más tablas

**Pregunta:** ¿Qué tratamientos se han aplicado, a qué mascota, de quién es, qué veterinario atendió la cita y cuándo fue?

**Sentencia** (`consultas/14-reunion-cinco-tablas.sql`):
```sql
SELECT t.codigo_tratamiento, t.descripcion,
       m.nombre AS mascota,
       d.nombre || ' ' || d.apellidos AS dueno,
       v.nombre || ' ' || v.apellidos AS veterinario,
       c.fecha AS fecha_cita
FROM tratamiento t
JOIN cita c         ON c.codigo_mascota = t.codigo_mascota
                   AND c.codigo_cita    = t.codigo_cita
JOIN mascota m      ON m.codigo_mascota = c.codigo_mascota
JOIN dueno d        ON d.codigo_dueno = m.codigo_dueno
JOIN veterinario v  ON v.codigo_veterinario = c.codigo_veterinario
ORDER BY t.codigo_tratamiento;
```

**Resultado:** 300 filas (primeras 8).

| codigo_tratamiento | descripcion | mascota | dueno | veterinario | fecha_cita |
|---|---|---|---|---|---|
| 1 | Antialérgico | Inari | Pablo Reyes Martínez | Paola Hernández Castillo | 2026-05-19 |
| 2 | Limpieza de oídos | Cinna | Héctor Castillo Castillo | Ricardo Aguilar Ramírez | 2026-09-06 |
| 3 | Antibiótico por 7 días | Smokey | Paola Aguilar Pérez | Gabriela Gutiérrez López | 2026-10-16 |
| 4 | Curación de herida | Tucker | Sergio Flores Vázquez | Elena Hernández Ramírez | 2026-06-08 |
| 5 | Desparasitación | Talia | Diego Pérez Gutiérrez | Ricardo Ortiz Martínez | 2026-09-10 |
| 6 | Antibiótico por 7 días | Lorenzo | Daniela Morales Reyes | Jorge Jiménez Morales | 2026-04-10 |
| 7 | Curación de herida | Blanket | Fernanda Torres Hernández | Gabriela Gutiérrez López | 2026-07-05 |
| 8 | Limpieza de oídos | Memphis | Jorge Castillo Díaz | Paola Hernández Castillo | 2026-08-02 |
| … | … | … | … | … | … |

**Comprobación:** se contrastó con que sale una fila por tratamiento: ningún tratamiento se perdió ni se duplicó en las cuatro reuniones. La verificación da 300 filas, igual que la consulta.

La reunión con `cita` usa las dos columnas de su llave; con una sola se mezclarían citas de distintas mascotas.

## Consulta 15 · Operaciones de conjuntos: UNION

**Pregunta:** ¿Qué mascotas han tenido problemas de oído, ya sea por un diagnóstico de otitis o por un tratamiento de limpieza de oídos?

**Sentencia** (`consultas/15-union.sql`):
```sql
SELECT codigo_mascota FROM cita WHERE diagnostico = 'Otitis leve'
UNION
SELECT codigo_mascota FROM tratamiento WHERE descripcion = 'Limpieza de oídos'
ORDER BY codigo_mascota;
```

**Resultado:** 111 filas (primeras 8).

| codigo_mascota |
|---|
| 4 |
| 8 |
| 10 |
| 17 |
| 25 |
| 27 |
| 29 |
| 30 |
| … |

**Comprobación:** se contrastó con el mismo número de mascotas con dos EXISTS unidos por OR. La verificación da 111 filas, igual que la consulta.

**Con UNION ALL:** 123 (frente a 111).

UNION elimina repetidos; UNION ALL dejaría a las mascotas que cumplen ambas condiciones, o varias veces la misma, contadas de más.

## Consulta 16 · Operaciones de conjuntos: EXCEPT

**Pregunta:** ¿Qué mascotas con diagnóstico de control de peso nunca han recibido el tratamiento de dieta de control de peso?

**Sentencia** (`consultas/16-except.sql`):
```sql
SELECT codigo_mascota FROM cita WHERE diagnostico = 'Control de peso'
EXCEPT
SELECT codigo_mascota FROM tratamiento WHERE descripcion = 'Dieta de control de peso'
ORDER BY codigo_mascota;
```

**Resultado:** 51 filas (primeras 8).

| codigo_mascota |
|---|
| 1 |
| 3 |
| 6 |
| 8 |
| 9 |
| 14 |
| 22 |
| 33 |
| … |

**Comprobación:** se contrastó con el mismo número de mascotas con EXISTS y NOT EXISTS. La verificación da 51 filas, igual que la consulta.

## Dónde la reunión interna perdería filas

- **Consulta 12:** con JOIN interno saldrían 176 dueños en lugar de 203; los 27 que no tienen mascota solo los conserva la reunión externa.
- Las consultas 11, 13 y 14 son internas a propósito: solo interesan las filas con pareja (citas de gatos, parejas de mascotas, tratamientos con su cita).
