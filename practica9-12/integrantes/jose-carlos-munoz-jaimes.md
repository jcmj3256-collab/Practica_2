# Aporte individual — Prácticas 9, 10, 11 y 12

**Integrante:** José Carlos Muñoz Jaimes

Los resultados son los que devolvió la base completa de la clínica (PostgreSQL). Las capturas de RelaX usan el grupo de muestra, por eso allí el número de filas es menor.

Ninguna de estas consultas repite las del equipo. Las dos primeras son correlacionadas.

---

## Consulta 1 · Mascotas más viejas que el promedio de su especie

**Tipo:** correlacionada

**Pregunta:** ¿Qué mascotas son mayores que la edad promedio de su propia especie?

**Álgebra relacional (RelaX):**
```text
pi codigo_mascota, nombre, especie, edad (
  sigma edad > promedio (
    mascota natural join (gamma especie; avg(edad) -> promedio (mascota))))
```
La reunión natural es segura aquí: la tabla agrupada solo tiene `especie` y `promedio`, y de ellas `mascota` solo comparte `especie`.

**Captura de RelaX:** `evidencias/jose-9-12-consulta1.png`

**SQL:**
```sql
SELECT m.codigo_mascota, m.nombre, m.especie, m.edad
FROM mascota m
WHERE m.edad > (SELECT AVG(x.edad)
                FROM mascota x
                WHERE x.especie = m.especie)
ORDER BY m.especie, m.edad DESC, m.codigo_mascota;
```

**Resultado:** 199 filas (primeras 8).

| codigo_mascota | nombre | especie | edad |
|---|---|---|---|
| 212 | Cosmo | Gato | 18 |
| 226 | Remy | Gato | 18 |
| 229 | Leonard "Lenny" | Gato | 18 |
| 232 | Stella Marie | Gato | 18 |
| 255 | Niles | Gato | 18 |
| 284 | Cinna | Gato | 18 |
| 300 | Meep | Gato | 18 |
| 307 | Fred | Gato | 18 |
| … | … | … | … |

**Comprobación:** se contrastó con la versión del álgebra (reunión con el promedio por especie); la diferencia en ambos sentidos (`EXCEPT`) es de 0 filas.

**Cómo funciona:** La subconsulta se vuelve a calcular para cada mascota `m`, porque usa `m.especie`: por eso es **correlacionada**. Las mascotas sin edad nunca cumplen la condición, y los conejos tampoco, porque su promedio es nulo (sin edades registradas).

---

## Consulta 2 · Dueños cuyas mascotas han tenido todas al menos una cita

**Tipo:** correlacionada, «todos»

**Pregunta:** ¿Qué dueños tienen mascotas y todas ellas han tenido por lo menos una cita?

**Cálculo de tuplas (RelaX):**
```text
{ d.codigo_dueno, d.nombre, d.apellidos |
  dueno(d) and exists m (mascota(m) and m.codigo_dueno = d.codigo_dueno)
  and not exists m2 (mascota(m2) and m2.codigo_dueno = d.codigo_dueno
      and not exists c (cita(c) and c.codigo_mascota = m2.codigo_mascota)) }
```
«Todas sus mascotas tienen cita» se escribe como «no existe una mascota suya que no tenga cita». El primer `exists` deja fuera a los dueños sin mascotas, para quienes «todas» se cumpliría sin decir nada.

**Captura de RelaX:** `evidencias/jose-9-12-consulta2.png`

**SQL:**
```sql
SELECT d.codigo_dueno, d.nombre, d.apellidos
FROM dueno d
WHERE EXISTS (SELECT 1 FROM mascota m WHERE m.codigo_dueno = d.codigo_dueno)
  AND NOT EXISTS (SELECT 1 FROM mascota m2
                  WHERE m2.codigo_dueno = d.codigo_dueno
                    AND NOT EXISTS (SELECT 1 FROM cita c
                                    WHERE c.codigo_mascota = m2.codigo_mascota))
ORDER BY d.codigo_dueno;
```

**Resultado:** 124 filas (primeras 8).

| codigo_dueno | nombre | apellidos |
|---|---|---|
| 1 | Miguel | López Ortiz |
| 3 | Fernanda | Sánchez García |
| 4 | Natalia | Torres González |
| 5 | Fernanda | Torres López |
| 7 | Lucía | Jiménez López |
| 8 | Carlos | García Ruiz |
| 11 | Lucía | Mendoza García |
| 14 | Andrés | Aguilar López |
| … | … | … |

**Comprobación:** se contrastó con un conteo (mascotas del dueño = mascotas con cita); la diferencia en ambos sentidos (`EXCEPT`) es de 0 filas.

**Cómo funciona:** Son tres niveles de `EXISTS`: dueño, mascota suya y cita de esa mascota. Cada nivel usa una variable del nivel anterior, por eso es correlacionada.

---

## Consulta 3 · Veterinarios con más de 15 tratamientos aplicados

**Tipo:** agrupación con reuniones

**Pregunta:** ¿Qué veterinarios han atendido citas en las que se aplicaron más de 15 tratamientos en total?

**Álgebra relacional (RelaX):**
```text
sigma tratamientos > 15 (
  gamma codigo_veterinario, nombre, apellidos; count(*) -> tratamientos (
    (veterinario join veterinario.codigo_veterinario = cita.codigo_veterinario (cita))
    join cita.codigo_mascota = tratamiento.codigo_mascota
         and cita.codigo_cita = tratamiento.codigo_cita (tratamiento)))
```
σ va por fuera de γ porque la condición usa `tratamientos`, que solo existe después de agrupar (en SQL es `HAVING`). La reunión con `tratamiento` usa las dos columnas que identifican una cita. En el grupo de muestra de RelaX ningún veterinario llega a 15 (el máximo es 2), así que allí la captura usa el umbral `> 1`.

**Captura de RelaX:** `evidencias/jose-9-12-consulta3.png`

**SQL:**
```sql
SELECT v.codigo_veterinario, v.nombre, v.apellidos, COUNT(*) AS tratamientos
FROM veterinario v
JOIN cita c ON c.codigo_veterinario = v.codigo_veterinario
JOIN tratamiento t ON t.codigo_mascota = c.codigo_mascota
                  AND t.codigo_cita    = c.codigo_cita
GROUP BY v.codigo_veterinario, v.nombre, v.apellidos
HAVING COUNT(*) > 15
ORDER BY tratamientos DESC, v.codigo_veterinario;
```

**Resultado:** 8 filas.

| codigo_veterinario | nombre | apellidos | tratamientos |
|---|---|---|---|
| 5 | Fernanda | Reyes Cruz | 22 |
| 10 | Paola | Hernández Castillo | 20 |
| 15 | Iván | López Mendoza | 19 |
| 17 | Jorge | Jiménez Morales | 19 |
| 8 | Carlos | Rodríguez Ruiz | 18 |
| 4 | Renata | Cruz Ramírez | 17 |
| 13 | Sergio | Ruiz Ramírez | 17 |
| 12 | Ana | Ortiz Gutiérrez | 16 |

**Comprobación:** se contrastó con un conteo por subconsulta, veterinario por veterinario; la diferencia en ambos sentidos (`EXCEPT`) es de 0 filas.

**Cómo funciona:** Cada fila de la reunión es un tratamiento con la cita y el veterinario que lo atendió. Agrupar por veterinario y contar da los tratamientos de cada uno; `HAVING` descarta a los de 15 o menos.

---

## Explicación de un disparador del equipo

**Disparador `trg_validar_cita_before`** (migración `02-disparadores.sql`).

Es un disparador `BEFORE INSERT OR UPDATE` sobre `cita`, por fila. Antes de guardar una cita revisa su fecha: si `NEW.fecha` es anterior a `CURRENT_DATE`, lanza una excepción y la operación se cancela; si no, devuelve `NEW` y la cita se guarda.

**Por qué es un disparador y no una restricción:** un `CHECK` compara cada fila con valores fijos y no está pensado para depender de la fecha de hoy, que cambia con el tiempo, así que no sirve para esta regla. `UNIQUE` y las llaves foráneas tampoco comparan fechas.

**Dónde actúa y dónde no:** al insertar una cita con fecha `2020-01-01` se rechaza con el mensaje de la regla; con una fecha de mañana pasa. Un `DELETE` o un `SELECT` no lo activan, porque solo está definido para `INSERT` y `UPDATE`.

**Un detalle que hay que cuidar:** como también se dispara en `UPDATE`, corregir una cita que ya pasó (por ejemplo, agregarle el diagnóstico) también se rechazaría, porque su fecha ya es anterior a hoy. Para evitarlo, el disparador podría revisar la fecha solo en `INSERT`, o en `UPDATE` solo cuando la fecha cambie (`OLD.fecha IS DISTINCT FROM NEW.fecha`).

**Con 100 000 filas:** se ejecuta una vez por fila y agrega 100 000 llamadas a la función. En una carga histórica de citas pasadas todas se rechazarían, así que habría que desactivarlo durante la carga.
