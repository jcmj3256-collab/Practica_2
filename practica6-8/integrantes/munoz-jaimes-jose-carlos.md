# Aporte individual — Práctica integrada 6–8 (Clínica Veterinaria)

**Integrante:** Jose Carlos Muñoz Jaimes

Las capturas usan el grupo de RelaX (muestra); el SQL se ejecuta sobre la base completa, por eso los resultados difieren en número.

---

## Consulta 1 · Selección y conteo

**Pregunta:** ¿Cuántos veterinarios no tienen ninguna especialidad?

**Álgebra / RelaX:**
```
gamma ; count(codigo_veterinario) -> veterinarios_sin_especialidad (
  sigma es_dermatologo = false and es_cirujano = false (veterinario))
```

![Consulta 1](jose-consulta1.png)

**SQL:**
```sql
SELECT COUNT(veterinario.codigo_veterinario) AS veterinarios_sin_especialidad
FROM veterinario
WHERE veterinario.es_dermatologo = false AND veterinario.es_cirujano = false;
```

---

## Consulta 2 · Reunión externa izquierda

**Pregunta:** ¿Qué citas no tienen ningún tratamiento relacionado?

**Álgebra / RelaX:**
```
pi cita.codigo_mascota, cita.codigo_cita (
  sigma codigo_tratamiento = null (
    cita left outer join
      cita.codigo_cita = tratamiento.codigo_cita
      and cita.codigo_mascota = tratamiento.codigo_mascota
    (tratamiento)))
```

![Consulta 2](jose-consulta2.png)

**SQL:**
```sql
SELECT cita.codigo_cita, cita.codigo_mascota
FROM cita
LEFT JOIN tratamiento
  ON cita.codigo_cita = tratamiento.codigo_cita
 AND cita.codigo_mascota = tratamiento.codigo_mascota
WHERE tratamiento.codigo_tratamiento IS NULL;
```

---

## Consulta 3 · Agrupación, renombre y reuniones

**Pregunta:** ¿Qué veterinario atendió la primera cita de cada mascota que ha tenido citas?

**Álgebra / RelaX:**
```
pi cita.codigo_mascota, veterinario.nombre, veterinario.apellidos (
  cita join cita.fecha = p.primera_fecha and cita.codigo_mascota = p.codigo_mascota
  rho p (gamma codigo_mascota; MIN(fecha) -> primera_fecha (cita))
  join veterinario)
```

![Consulta 3](jose-consulta3.png)

**SQL:**
```sql
SELECT cita.codigo_mascota, veterinario.nombre, veterinario.apellidos
FROM cita
JOIN (SELECT codigo_mascota, MIN(fecha) AS primera_fecha
      FROM cita
      GROUP BY codigo_mascota) AS p
  ON cita.fecha = p.primera_fecha
 AND cita.codigo_mascota = p.codigo_mascota
JOIN veterinario
  ON cita.codigo_veterinario = veterinario.codigo_veterinario
ORDER BY cita.codigo_mascota;
```

Si una mascota tuvo dos citas en su primera fecha, aparece una fila por cada una.

---
