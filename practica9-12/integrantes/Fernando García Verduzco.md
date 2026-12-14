# Aporte Individual — Fernando García Verduzco (`FERVERDZ18`)

## 1. Consultas realizadas y verificadas en la Clínica Veterinaria

### Consulta 1: Mascotas de especie Gato (TRC en RelaX)
- **Expresión TRC (RelaX):**
  ```text
  { m.codigo_mascota, m.nombre | m ∈ mascota ∧ m.especie = 'Gato' }
  ```
- **SQL equivalente:**
  ```sql
  SELECT codigo_mascota, nombre
  FROM mascota
  WHERE especie = 'Gato';
  ```
- **Resultado:** `101 | 'Michi'` y `103 | 'Luna'`.

### Consulta 2: Mascotas con dueño registrado (`EXISTS` en TRC / RelaX)
- **Expresión TRC (RelaX):**
  ```text
  { m.codigo_mascota, m.nombre | m ∈ mascota ∧ ∃ d (d ∈ dueno ∧ d.codigo_dueno = m.codigo_dueno) }
  ```
- **SQL equivalente:**
  ```sql
  SELECT m.codigo_mascota, m.nombre
  FROM mascota m
  WHERE EXISTS (
    SELECT 1 FROM dueno d WHERE d.codigo_dueno = m.codigo_dueno
  );
  ```
- **Resultado:** `104 | 'Max'`.

### Consulta 3: Mascotas con al menos un tratamiento (`EXISTS` en TRC / RelaX)
- **Expresión TRC (RelaX):**
  ```text
  { m.codigo_mascota, m.nombre | m ∈ mascota ∧ ∃ t (t ∈ tratamiento ∧ t.codigo_mascota = m.codigo_mascota) }
  ```
- **SQL equivalente:**
  ```sql
  SELECT m.codigo_mascota, m.nombre
  FROM mascota m
  WHERE EXISTS (
    SELECT 1 FROM tratamiento t WHERE t.codigo_mascota = m.codigo_mascota
  );
  ```
- **Resultado:** `101 | 'Michi'`.

### Consulta 4: Mascotas sin tratamientos registrados (`NOT EXISTS` en TRC / RelaX)
- **Expresión TRC (RelaX):**
  ```text
  { m.codigo_mascota, m.nombre | m ∈ mascota ∧ ¬∃ t (t ∈ tratamiento ∧ t.codigo_mascota = m.codigo_mascota) }
  ```
- **SQL equivalente:**
  ```sql
  SELECT m.codigo_mascota, m.nombre
  FROM mascota m
  WHERE NOT EXISTS (
    SELECT 1 FROM tratamiento t WHERE t.codigo_mascota = m.codigo_mascota
  );
  ```
- **Resultado:** `103 | 'Luna'` y `104 | 'Max'`.

### Consulta 5: Mascotas atendidas por todos los veterinarios con citas (`NOT EXISTS` doble en TRC / RelaX)
- **Expresión TRC (RelaX):**
  ```text
  { m.codigo_mascota, m.nombre | m ∈ mascota ∧ ¬∃ c1 (c1 ∈ cita ∧ ¬∃ c2 (c2 ∈ cita ∧ c2.codigo_mascota = m.codigo_mascota ∧ c2.codigo_veterinario = c1.codigo_veterinario)) }
  ```
- **SQL equivalente:**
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
- **Resultado:** `101 | 'Michi'`.

### Consulta 6: Conteo de citas por mascota (`total_citas` en PostgreSQL)
- **SQL:**
  ```sql
  SELECT codigo_mascota, nombre, total_citas
  FROM mascota
  ORDER BY codigo_mascota;
  ```
- **Resultado:** `101 | Michi | 2`, `103 | Luna | 1` y `104 | Max | 1`.

---

## 2. Explicación del disparador `trg_validar_cita_before`
Con mis palabras, este disparador se ejecuta **antes** (`BEFORE`) de insertar o actualizar una fila en `cita` y evalúa cada registro por fila (`FOR EACH ROW`). Si la fecha de la cita es menor que la fecha actual (`CURRENT_DATE`), lanza un error (`RAISE EXCEPTION`) y aborta la operación para impedir agendar citas en fechas pasadas. Un `CHECK` estático no basta igual porque la regla depende de la fecha actual al momento de operar, y una llave foránea o `UNIQUE` tampoco valida fechas.