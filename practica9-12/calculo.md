# Cálculo Relacional — Clínica Veterinaria

## Ejercicio 1.1: Consultas en Cálculo de Tuplas (TRC)

### 1. Mascotas de especie Gato
- **Pregunta:** ¿Cuáles son el código y nombre de las mascotas cuya especie es `'Gato'`?
- **Cálculo de tuplas:**
  $$\{ m.\text{codigo\_mascota}, m.\text{nombre} \mid \text{mascota}(m) \land m.\text{especie} = \text{'Gato'} \}$$
- **SQL equivalente:**
  ```sql
  SELECT codigo_mascota, nombre
  FROM mascota
  WHERE especie = 'Gato';
  ```
- **Comprobación:** Devuelve las 2 filas esperadas (`101 | Michi` y `103 | Luna`).
- **Evidencia TRC:** ![TRC 1](evidencias/trc-01-mascotas-gato.png)**

### 2. Mascotas con dueño registrado (`EXISTS`)
- **Pregunta:** ¿Qué mascotas tienen un dueño asociado en la relación `dueno`?
- **Cálculo de tuplas:**
  $$\{ m.\text{codigo\_mascota}, m.\text{nombre} \mid \text{mascota}(m) \land \exists d \, (\text{dueno}(d) \land d.\text{codigo\_dueno} = m.\text{codigo\_dueno}) \}$$
- **SQL equivalente:**
  ```sql
  SELECT m.codigo_mascota, m.nombre
  FROM mascota m
  WHERE EXISTS (
    SELECT 1 FROM dueno d WHERE d.codigo_dueno = m.codigo_dueno
  );
  ```
- **Comprobación:** Devuelve 1 fila (`104 | Max`), coincidiendo con el `INNER JOIN` entre `mascota` y `dueno`.
- **Evidencia TRC:** ![TRC 2](evidencias/trc-02-dueno-exists.png)**

### 3. Mascotas con al menos un tratamiento (`EXISTS`)
- **Pregunta:** ¿Qué mascotas tienen al menos un tratamiento aplicado?
- **Cálculo de tuplas:**
  $$\{ m.\text{codigo\_mascota}, m.\text{nombre} \mid \text{mascota}(m) \land \exists t \, (\text{tratamiento}(t) \land t.\text{codigo\_mascota} = m.\text{codigo\_mascota}) \}$$
- **SQL equivalente:**
  ```sql
  SELECT m.codigo_mascota, m.nombre
  FROM mascota m
  WHERE EXISTS (
    SELECT 1 FROM tratamiento t WHERE t.codigo_mascota = m.codigo_mascota
  );
  ```
- **Comprobación:** Devuelve 1 fila (`101 | Michi`), verificada en la consulta 23.
- **Evidencia TRC:** ![TRC 3](evidencias/trc-03-tratamiento-exists.png)**

### 4. Mascotas sin tratamientos registrados (`NOT EXISTS`)
- **Pregunta:** ¿Qué mascotas no han recibido ningún tratamiento?
- **Cálculo de tuplas:**
  $$\{ m.\text{codigo\_mascota}, m.\text{nombre} \mid \text{mascota}(m) \land \neg \exists t \, (\text{tratamiento}(t) \land t.\text{codigo\_mascota} = m.\text{codigo\_mascota}) \}$$
- **SQL equivalente:**
  ```sql
  SELECT m.codigo_mascota, m.nombre
  FROM mascota m
  WHERE NOT EXISTS (
    SELECT 1 FROM tratamiento t WHERE t.codigo_mascota = m.codigo_mascota
  );
  ```
- **Comprobación:** Devuelve 2 filas (`103 | Luna` y `104 | Max`), coincidiendo con la consulta 15.
- **Evidencia TRC:** ![TRC 4](evidencias/trc-04-sin-tratamiento-not-exists.png)**

### 5. Mascotas atendidas por todos los veterinarios con citas (`NOT EXISTS` doble)
- **Pregunta:** ¿Qué mascotas han tenido citas con todos los veterinarios registrados en `cita`?
- **Cálculo de tuplas:**
  $$\{ m.\text{codigo\_mascota}, m.\text{nombre} \mid \text{mascota}(m) \land \neg \exists c_1 \, (\text{cita}(c_1) \land \neg \exists c_2 \, (\text{cita}(c_2) \land c_2.\text{codigo\_mascota} = m.\text{codigo\_mascota} \land c_2.\text{codigo\_veterinario} = c_1.\text{codigo\_veterinario})) \}$$
- **SQL equivalente:**
  ```sql
  SELECT m.codigo_mascota, m.nombre
  FROM mascota m
  WHERE NOT EXISTS (
    SELECT 1 FROM cita c1
    WHERE NOT EXISTS (
      SELECT 1 FROM cita c2
      WHERE c2.codigo_mascota = m.codigo_mascota
        AND c2.codigo_veterinario = c1.codigo_veterinario
    )
  );
  ```
- **Comprobación:** Devuelve 0 filas, ya que ningún animal cubre la totalidad de veterinarios distintos en `cita` (consulta 24).
- **Evidencia TRC:** ![TRC 5](evidencias/trc-05-todos-veterinarios.png)**

---

## Ejercicio 1.2: Cálculo de Dominios (DRC)
- **Consulta 1 en cálculo de dominios:**
  $$\{ \langle c, n \rangle \mid \exists e, r, s, ed, p, a, cd \, (\text{mascota}(c, n, e, r, s, ed, p, a, cd) \land e = \text{'Gato'}) \}$$
- **Comparación con cálculo de tuplas:** En cálculo de tuplas solo se declara una variable de tupla ($m$) ligada a `mascota` y se accede por nombre de atributo ($m.\text{especie}$), mientras que en cálculo de dominios se deben listar variables posicionales para cada columna de la relación ($c, n, e, \dots$), haciendo más legible y menos propenso a errores de posición al cálculo de tuplas.

---

## Ejercicio 1.3: Una pregunta en tres lenguajes (División)
- **Pregunta:** Obtener el código de las mascotas que tienen citas con todos los veterinarios presentes en `cita`.
- **Álgebra Relacional (procedimental — indica *cómo* calcularlo mediante proyección, producto cartesiano y diferencia):**
  $$\pi_{\text{codigo\_mascota, codigo\_veterinario}}(\text{cita}) \div \pi_{\text{codigo\_veterinario}}(\text{cita})$$
- **Cálculo Relacional de Tuplas (declarativo — indica *qué* condición cumplen las tuplas):**
  $$\{ m.\text{codigo\_mascota} \mid \text{mascota}(m) \land \neg \exists c_1 \, (\text{cita}(c_1) \land \neg \exists c_2 \, (\text{cita}(c_2) \land c_2.\text{codigo\_mascota} = m.\text{codigo\_mascota} \land c_2.\text{codigo\_veterinario} = c_1.\text{codigo\_veterinario})) \}$$
- **SQL (declarativo con doble `NOT EXISTS`):**
  ```sql
  SELECT m.codigo_mascota
  FROM mascota m
  WHERE NOT EXISTS (
    SELECT 1 FROM cita c1
    WHERE NOT EXISTS (
      SELECT 1 FROM cita c2
      WHERE c2.codigo_mascota = m.codigo_mascota
        AND c2.codigo_veterinario = c1.codigo_veterinario
    )
  );
  ```
- **Comprobación:** Las tres expresiones evalúan el mismo cociente relacional y producen el mismo conjunto resultado (`0 filas` con los datos actuales).