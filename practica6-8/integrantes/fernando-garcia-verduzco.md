# Aporte Individual — Práctica Integrada 6–8 (Clínica Veterinaria)

**Integrante:** Fernando García Verduzco (`FERVERDZ18`)

---

## Consulta 1 (Reunión Externa Izquierda — *Left Outer Join*)

* **Pregunta:** ¿Cuáles son todas las mascotas registradas y sus citas (código de cita, fecha y diagnóstico), incluyendo aquellas mascotas que todavía no tienen citas registradas?
* **Álgebra relacional:**
  $$\pi_{\text{mascota.codigo\_mascota},\,\text{nombre},\,\text{especie},\,\text{codigo\_cita},\,\text{fecha},\,\text{diagnostico}}(\text{mascota} \mathbin{\text{⟕}}_{\text{mascota.codigo\_mascota}=\text{cita.codigo\_mascota}} \text{cita})$$
* **Expresión para RelaX:**
  ```text
  pi mascota.codigo_mascota, nombre, especie, codigo_cita, fecha, diagnostico (
    mascota left outer join mascota.codigo_mascota = cita.codigo_mascota cita
  )
  ```
* **Captura de RelaX:**
  <!-- AQUÍ VA LA IMAGEN 1: capturas/fernando-consulta1-left-join.png -->
  <img width="2516" height="1338" alt="fernando-consulta1-left-join" src="https://github.com/user-attachments/assets/6d5817ae-dcd7-45cf-b7b8-dddf7d9b06da" />
* **SQL (PostgreSQL):**
  ```sql
  SELECT
    m.codigo_mascota,
    m.nombre,
    m.especie,
    c.codigo_cita,
    c.fecha,
    c.diagnostico
  FROM mascota AS m
  LEFT JOIN cita AS c
    ON m.codigo_mascota = c.codigo_mascota
  ORDER BY m.codigo_mascota, c.codigo_cita;
  ```

---

## Consulta 2 (Selección y Proyección sobre Veterinarios Cirujanos con $\ge 100$ Cirugías)

* **Pregunta:** ¿Qué veterinarios cirujanos han realizado al menos 100 cirugías, mostrando su código, nombre, apellidos y cantidad de cirugías?
* **Álgebra relacional:**
  $$\pi_{\text{codigo\_veterinario},\,\text{nombre},\,\text{apellidos},\,\text{num\_cirugias}}(\sigma_{\text{es\_cirujano} = \text{true} \land \text{num\_cirugias} \ge 100}(\text{veterinario}))$$
* **Expresión para RelaX:**
  ```text
  pi codigo_veterinario, nombre, apellidos, num_cirugias (
    sigma es_cirujano = true and num_cirugias >= 100 (veterinario)
  )
  ```
* **Captura de RelaX:**
  <!-- AQUÍ VA LA IMAGEN 2: capturas/fernando-consulta2-cirujanos.png -->
  <img width="2512" height="1341" alt="fernando-consulta2-cirujanos" src="https://github.com/user-attachments/assets/938bc0a0-e134-4b3b-be84-745ca8999c7a" />
* **SQL (PostgreSQL):**
  ```sql
  SELECT
    codigo_veterinario,
    nombre,
    apellidos,
    num_cirugias
  FROM veterinario
  WHERE es_cirujano = TRUE
    AND num_cirugias >= 100
  ORDER BY codigo_veterinario;
  ```

---

## Consulta 3 (Reunión de Mascota, Cita y Tratamiento con Fecha de Vencimiento)

* **Pregunta:** ¿Qué tratamientos tienen fecha de vencimiento registrada, a qué mascota y especie pertenecen, cuándo se aplicaron y vencen, y qué diagnóstico tuvo la cita?
* **Álgebra relacional:**
  $$\pi_{\text{nombre},\,\text{especie},\,\text{descripcion},\,\text{fecha\_tratamiento},\,\text{fecha\_vencimiento},\,\text{diagnostico}}\Big(\sigma_{\text{fecha\_vencimiento} \neq \text{null}}\big((\text{mascota} \bowtie \text{cita}) \bowtie \text{tratamiento}\big)\Big)$$
* **Expresión para RelaX:**
  ```text
  pi nombre, especie, descripcion, fecha_tratamiento, fecha_vencimiento, diagnostico (
    sigma fecha_vencimiento != null (
      (mascota join cita) join tratamiento
    )
  )
  ```
* **Captura de RelaX:**
  <!-- AQUÍ VA LA IMAGEN 3: capturas/fernando-consulta3-vencimientos.png -->
  <img width="2503" height="1274" alt="fernando-consulta3-vencimientos" src="https://github.com/user-attachments/assets/8ce7e5a7-a242-4382-b5a2-837937300170" />
* **SQL (PostgreSQL):**
  ```sql
  SELECT
    m.nombre,
    m.especie,
    t.descripcion,
    t.fecha_tratamiento,
    t.fecha_vencimiento,
    c.diagnostico
  FROM tratamiento AS t
  JOIN cita AS c
    ON t.codigo_mascota = c.codigo_mascota
   AND t.codigo_cita = c.codigo_cita
  JOIN mascota AS m
    ON m.codigo_mascota = c.codigo_mascota
  WHERE t.fecha_vencimiento IS NOT NULL
  ORDER BY t.codigo_tratamiento;
  ```

---

## Explicación de una Descomposición de la Parte 1 (§1.3.3 — `ficha_cita_legacy`)

La tabla `ficha_cita_legacy` reúne 18 atributos en una sola estructura (datos de la cita, mascota, dueño y veterinario) con `{cód_mascota, cód_cita}` como llave principal. Aunque cumple con 1FN por tener valores atómicos, al mezclar entidades genera anomalías de inserción, actualización y borrado (por ejemplo, tener que actualizar el mismo dato repetido en varias filas o perder información de contacto si se elimina una cita).

La descomposición paso a paso de la sección 1.3.3 separa esas dependencias sin perder información:

* **Paso 1 — Dependencia parcial de la mascota (`L2`):** Los atributos propios de la mascota y su dueño dependen solo de `cód_mascota` (parte de `{cód_mascota, cód_cita}`), por lo que se separa en `R_a` (cierre `{cód_mascota}+`, 10 atributos) y `R_b` (el resto con `cód_mascota`). Como `cód_mascota` es llave de `R_a`, la reunión es sin pérdida.
* **Paso 2 — Dependencia parcial del veterinario (`L5`):** En `R_b`, los datos del veterinario dependen de `cód_vet` (o cédula), por lo que se extrae `R4 (veterinario)` y queda `R1 (cita)` con los datos de la consulta y las referencias. Al ser `cód_vet` llave de `R4`, se conserva la reunión sin pérdida.
* **Paso 3 — Dependencia transitiva del dueño (`L3`):** En `R_a`, los datos del dueño dependen de `cód_dueño` a través de `cód_mascota`, por lo que se separa `R3 (dueno)` con `{cód_dueño}+` y queda `R2 (mascota)` enlazada por `cód_dueño`.

Como resultado, `R1 (cita)`, `R2 (mascota)`, `R3 (dueno)` y `R4 (veterinario)` quedan en **BCNF**, conservan las dependencias funcionales y permiten reconstruir la información sin tuplas espurias.
