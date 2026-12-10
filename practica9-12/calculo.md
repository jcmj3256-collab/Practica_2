# Cálculo relacional — Práctica 9 (proyecto propio: Clínica Veterinaria)

Se usa el grupo de RelaX generado por `practica6-8/relax/exportar-grupo.sh` (pestaña TRC). RelaX no acepta ∀: se escribe como `not exists … not …`. Cada variable queda atada a su relación (`dueno(d)`, `mascota(m)`, …). Los resultados y las comprobaciones corresponden a la base completa en PostgreSQL; las capturas, al grupo de muestra, por eso el número de filas es menor.

## Ejercicio 1.1 · Cinco consultas en cálculo de tuplas

### Consulta 1 · ∃

**Pregunta:** ¿Qué dueños tienen al menos un gato?

**Expresión para RelaX (TRC):**
```text
{ d.codigo_dueno, d.nombre, d.apellidos | dueno(d) and exists m (mascota(m) and m.codigo_dueno = d.codigo_dueno and m.especie = 'Gato') }
```

**Captura de RelaX:** `evidencias/calculo-1.png`

**SQL equivalente:**
```sql
SELECT d.codigo_dueno, d.nombre, d.apellidos
FROM dueno d
WHERE EXISTS (SELECT 1 FROM mascota m
              WHERE m.codigo_dueno = d.codigo_dueno AND m.especie = 'Gato');
```

**Comprobación:** en el gestor devuelve 129 filas. Se contrastó con una reunión con DISTINCT: la diferencia en ambos sentidos (`EXCEPT`) es de 0 filas, así que devuelven exactamente las mismas.

### Consulta 2 · ¬∃

**Pregunta:** ¿Qué mascotas no han tenido ninguna cita?

**Expresión para RelaX (TRC):**
```text
{ m.codigo_mascota, m.nombre | mascota(m) and not exists c (cita(c) and c.codigo_mascota = m.codigo_mascota) }
```

**Captura de RelaX:** `evidencias/calculo-2.png`

**SQL equivalente:**
```sql
SELECT m.codigo_mascota, m.nombre
FROM mascota m
WHERE NOT EXISTS (SELECT 1 FROM cita c
                  WHERE c.codigo_mascota = m.codigo_mascota);
```

**Comprobación:** en el gestor devuelve 59 filas. Se contrastó con una reunión externa con IS NULL: la diferencia en ambos sentidos (`EXCEPT`) es de 0 filas, así que devuelven exactamente las mismas.

### Consulta 3 · ∀ (como ¬∃¬)

**Pregunta:** ¿Qué dueños tienen mascotas y todas son perros?

**Expresión para RelaX (TRC):**
```text
{ d.codigo_dueno, d.nombre, d.apellidos | dueno(d) and exists m (mascota(m) and m.codigo_dueno = d.codigo_dueno) and not exists m2 (mascota(m2) and m2.codigo_dueno = d.codigo_dueno and m2.especie != 'Perro') }
```

**Captura de RelaX:** `evidencias/calculo-3.png`

**SQL equivalente:**
```sql
SELECT d.codigo_dueno, d.nombre, d.apellidos
FROM dueno d
WHERE EXISTS (SELECT 1 FROM mascota m WHERE m.codigo_dueno = d.codigo_dueno)
  AND NOT EXISTS (SELECT 1 FROM mascota m2
                  WHERE m2.codigo_dueno = d.codigo_dueno
                    AND m2.especie <> 'Perro');
```

**Comprobación:** en el gestor devuelve 46 filas. Se contrastó con GROUP BY con HAVING (total de mascotas = total de perros): la diferencia en ambos sentidos (`EXCEPT`) es de 0 filas, así que devuelven exactamente las mismas.

### Consulta 4 · ∃ con llave de dos columnas

**Pregunta:** ¿Qué citas tienen al menos un tratamiento registrado?

**Expresión para RelaX (TRC):**
```text
{ c.codigo_mascota, c.codigo_cita, c.fecha | cita(c) and exists t (tratamiento(t) and t.codigo_mascota = c.codigo_mascota and t.codigo_cita = c.codigo_cita) }
```

**Captura de RelaX:** `evidencias/calculo-4.png`

**SQL equivalente:**
```sql
SELECT c.codigo_mascota, c.codigo_cita, c.fecha
FROM cita c
WHERE EXISTS (SELECT 1 FROM tratamiento t
              WHERE t.codigo_mascota = c.codigo_mascota
                AND t.codigo_cita    = c.codigo_cita);
```

**Comprobación:** en el gestor devuelve 300 filas. Se contrastó con IN con pares de columnas: la diferencia en ambos sentidos (`EXCEPT`) es de 0 filas, así que devuelven exactamente las mismas.

### Consulta 5 · ∃ anidados

**Pregunta:** ¿Qué veterinarios dermatólogos han atendido a algún perro?

**Expresión para RelaX (TRC):**
```text
{ v.codigo_veterinario, v.nombre, v.apellidos | veterinario(v) and v.es_dermatologo = true and exists c (cita(c) and c.codigo_veterinario = v.codigo_veterinario and exists m (mascota(m) and m.codigo_mascota = c.codigo_mascota and m.especie = 'Perro')) }
```

**Captura de RelaX:** `evidencias/calculo-5.png`

**SQL equivalente:**
```sql
SELECT v.codigo_veterinario, v.nombre, v.apellidos
FROM veterinario v
WHERE v.es_dermatologo = true
  AND EXISTS (SELECT 1 FROM cita c
              WHERE c.codigo_veterinario = v.codigo_veterinario
                AND EXISTS (SELECT 1 FROM mascota m
                            WHERE m.codigo_mascota = c.codigo_mascota
                              AND m.especie = 'Perro'));
```

**Comprobación:** en el gestor devuelve 7 filas. Se contrastó con dos reuniones con DISTINCT: la diferencia en ambos sentidos (`EXCEPT`) es de 0 filas, así que devuelven exactamente las mismas.

### Cómo se tradujo
| Cálculo de tuplas | SQL |
|---|---|
| `∃ m (mascota(m) ∧ …)` | `EXISTS (SELECT 1 FROM mascota m WHERE …)` |
| `¬∃ c (cita(c) ∧ …)` | `NOT EXISTS (SELECT 1 FROM cita c WHERE …)` |
| `∀ m (P → Q)` | `¬∃ m (P ∧ ¬Q)`, es decir `NOT EXISTS (… P AND NOT Q)` |

La consulta 3 es la del «todos»: «todas sus mascotas son perros» se escribe como «no existe una mascota suya que no sea perro». Se añadió además `exists m (…)` para excluir a los 27 dueños sin mascotas, para quienes «todas» se cumpliría vacíamente.

## Ejercicio 1.2 · Cálculo de dominios

Se reescribe la consulta 1 (dueños con al menos un gato). Aquí cada variable representa **un valor** de una columna, no una fila, así que hay que nombrar todas las columnas de cada relación en su orden.

```text
{ ⟨cd, n, ap⟩ |
    ∃ co, te, di ( dueno(cd, n, ap, co, te, di)
      ∧ ∃ cm, nm, es, ra, ed, se, no, cp, pe ( mascota(cm, nm, es, ra, ed, se, no, cp, pe, cd)
          ∧ es = 'Gato' ) ) }
```

Orden de `dueno`: codigo_dueno, nombre, apellidos, correo, telefono, direccion. Orden de `mascota`: codigo_mascota, nombre, especie, raza, edad, sexo, notas, color_pelaje, peso_ideal, codigo_dueno.

| | Tuplas | Dominios |
|---|---|---|
| Variables | 2 (`d`, `m`) | 18 (3 libres y 15 ligadas) |
| Cómo se unen las relaciones | con la igualdad `m.codigo_dueno = d.codigo_dueno` | repitiendo la variable `cd` en las dos relaciones |
| Qué se dice de la especie | `m.especie = 'Gato'` | `es = 'Gato'` |

**Cuál resulta más clara:** la de tuplas. Tiene 2 variables en lugar de 18 y cada condición se lee con el nombre de la columna. En dominios hay que contar posiciones (la décima variable de `mascota` es el dueño) y declarar muchas variables que no se usan (`co`, `te`, `di`, `ra`, …). Su ventaja es que la unión se ve sin escribir ninguna igualdad: basta repetir `cd`, y por eso se parece a un join natural.

## Ejercicio 1.3 · Una pregunta en tres lenguajes

**Pregunta** (la división de las Prácticas 6–8): ¿Qué veterinarios han atendido a **todas** las especies de mascota que hay en la clínica?

**Álgebra relacional** (RelaX):
```text
especies = pi especie (mascota)
atendidas = pi codigo_veterinario, especie ((pi codigo_mascota, codigo_veterinario (cita)) natural join (pi codigo_mascota, especie (mascota)))
atendidas / especies
```
Se proyecta antes de reunir para que `cita` y `mascota` compartan solo `codigo_mascota`; con `cita natural join mascota` también se compararía `notas`, que existe en ambas tablas.

**Cálculo de tuplas** (RelaX):
```text
{ v.codigo_veterinario, v.nombre, v.apellidos | veterinario(v) and not exists e (mascota(e) and not exists c (cita(c) and c.codigo_veterinario = v.codigo_veterinario and exists m (mascota(m) and m.codigo_mascota = c.codigo_mascota and m.especie = e.especie))) }
```
Se lee: «veterinario tal que no existe una mascota `e` cuya especie no haya atendido». Recorrer las mascotas equivale a recorrer las especies.

**SQL:**
```sql
SELECT v.codigo_veterinario
FROM veterinario v
WHERE NOT EXISTS (
  SELECT 1 FROM mascota e
  WHERE NOT EXISTS (
    SELECT 1 FROM cita c JOIN mascota m ON m.codigo_mascota = c.codigo_mascota
    WHERE c.codigo_veterinario = v.codigo_veterinario AND m.especie = e.especie));
```

**Comprobación:** además de esta versión, se ejecutaron la división clásica con EXCEPT (π(R) − π((π(R) × S) − R)) y una con `GROUP BY … HAVING COUNT(DISTINCT especie) = (total de especies)`. Las tres devolvieron el mismo veterinario: **22 (Andrés Ibarra Luna)**, el único que ha atendido a las 3 especies (perro, gato y conejo). En el grupo de muestra de RelaX, que solo tiene perros y gatos, el resultado esperado es distinto (veterinarios 4 y 15).

**Qué lenguaje dice cómo y cuáles dicen qué**

| Lenguaje | ¿Cómo o qué? | En este caso |
|---|---|---|
| Álgebra | **Cómo**: una receta de operadores en orden | primero proyectar, luego reunir y al final dividir |
| Cálculo de tuplas | **Qué**: describe cómo debe ser cada fila del resultado | «no existe una especie que él no haya atendido» |
| SQL | **Qué** en su mayor parte; mezcla ambos | `NOT EXISTS` doble es el cálculo; `JOIN`, `GROUP BY` y `EXCEPT` son pasos |

El álgebra obliga a decidir el orden de las operaciones; el cálculo y `NOT EXISTS` solo declaran la condición y el gestor elige cómo ejecutarla. La división está en el álgebra como operador, pero SQL no la tiene, así que se expresa con el doble `NOT EXISTS` del cálculo.
