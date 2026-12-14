# Procedimientos Almacenados y Permisos — Clínica Veterinaria

## Ejercicio 4.3 · Procedimientos almacenados

Definidos en `practica9-12/migraciones/03-procedimientos.sql`.

### 1. `sp_registrar_cita_validada`
- **Propósito:** Registra una nueva cita médica validando fecha no pasada, diagnóstico no vacío y existencia de la mascota, y actualiza `mascota.activo = TRUE` (toca `cita` y `mascota`, y dispara `trg_mantener_total_citas` y `trg_auditar_mascota_after`).
- **Parámetros:** `p_codigo_mascota`, `p_codigo_cita`, `p_fecha`, `p_hora`, `p_diagnostico`, `p_codigo_veterinario`.
- **Validaciones y atomicidad:** Si cualquiera de las validaciones falla, `RAISE EXCEPTION` aborta la operación dejando la base intacta con un mensaje claro.
- **Comprobación (`practica9-12/pruebas/prueba-parte4.sql`):**
  - **Llamada exitosa:** Se invoca con una mascota existente y fecha `CURRENT_DATE + 10`.
    - Conteo en `cita`: `812 -> 813` (+1 fila)
    - `mascota.total_citas` de la mascota probada: `1 -> 2` (+1) y `auditoria_clinica`: `0 -> 2`
  - **Llamada rechazada:** Se invoca con un `codigo_mascota` inexistente (`MAX(codigo_mascota) + 9999`), lanzando `Validacion fallida: la mascota ... no existe.`
    - Conteo en `cita`: `813 -> 813` (sin cambios)

### 2. `sp_recalcular_totales_citas`
- **Propósito:** Procedimiento administrativo de mantenimiento para resincronizar `mascota.total_citas` contra los registros reales en `cita` (asignando `0` a las mascotas sin citas).
- **Parámetros:** Ninguno.
- **Comprobación:** Al ejecutarse después de cualquier carga masiva, `total_citas` coincide con `COUNT(*)` de `cita` para todas las mascotas.

### Portabilidad de procedimientos (PostgreSQL vs. MySQL/MariaDB)
El lenguaje procedimental **no es portable** entre gestores. Para llevar `03-procedimientos.sql` a MySQL/MariaDB habría que reescribir:
1. **Encabezado y delimitadores:** Cambiar `LANGUAGE plpgsql AS $$ ... $$;` por `DELIMITER // ... END //` (MySQL no usa `$$` ni `LANGUAGE plpgsql`).
2. **Parámetros:** Anteponer `IN` en cada parámetro (`IN p_codigo_mascota INT`, etc.).
3. **Errores:** Cambiar `RAISE EXCEPTION '...'` por `SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '...'`.
4. **Funciones y `UPDATE ... FROM`:** Cambiar `btrim()` por `TRIM()`, y reescribir el `UPDATE mascota m SET ... FROM (SELECT ...) sub` de `sp_recalcular_totales_citas` usando `UPDATE mascota m JOIN (SELECT ...) sub ON ... SET ...` (MySQL no soporta `UPDATE ... FROM`).
5. **Control de `SELECT EXISTS(...) INTO`:** En MySQL se asigna con `SELECT EXISTS(...) INTO v_existe;` y las variables locales llevan `DECLARE` sin bloque `BEGIN` previo al `IF`, cerrando cada `IF` con `END IF;` y usando `TINYINT(1)` en lugar de `BOOLEAN` nativo.

## Ejercicio 4.4 · Permisos sobre procedimientos (`SECURITY DEFINER`)

Definidos en `practica9-12/migraciones/04-permisos.sql` y verificados en `practica9-12/pruebas/prueba-parte4.sql`.

- **Configuración aplicada:**
  1. Se declaró `sp_registrar_cita_validada` con `SECURITY DEFINER` y `SET search_path = public, pg_temp` para ejecutarse con los permisos de su dueño.
  2. Se retiró a `rol_app` la escritura directa en `cita` (`REVOKE INSERT, UPDATE, DELETE ON cita FROM rol_app;`).
  3. Se otorgó `GRANT EXECUTE ON PROCEDURE sp_registrar_cita_validada(...) TO rol_app;`.
- **Demostración (`OK [6/6]` en `prueba-parte4.sql`):**
  - Bajo `SET LOCAL ROLE rol_app`, un `INSERT INTO cita ...` directo falla con `insufficient_privilege` (`permission denied for table cita`).
  - Bajo el mismo `rol_app`, `CALL sp_registrar_cita_validada(...)` se ejecuta con éxito y registra la cita validada.

### Matriz de permisos actualizada (respecto a Práctica 4)

| Rol | `dueno` | `mascota` | `veterinario` | `cita` | `tratamiento` | Vistas / Procedimientos |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `rol_consulta` | Sin acceso directo | `SELECT` | `SELECT` | `SELECT` | `SELECT` | `SELECT` en `vw_duenos_sin_contacto` (Ej. 2.2) |
| `rol_app` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT, INSERT, UPDATE` | Solo `SELECT` (escritura directa revocada) | `SELECT, INSERT, UPDATE, DELETE` | `EXECUTE` en `sp_registrar_cita_validada` (`SECURITY DEFINER`, Ej. 4.4) |
| `rol_admin` | Dueño (control total) | Dueño (control total) | Dueño (control total) | Dueño (control total) | Dueño (control total) | Dueño de vistas y procedimientos |