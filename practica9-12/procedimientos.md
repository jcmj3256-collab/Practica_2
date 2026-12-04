# Procedimientos Almacenados — Clínica Veterinaria

## 1. `sp_registrar_cita_validada`
- **Propósito:** Registra una nueva cita médica validando fecha, diagnóstico no vacío y existencia de la mascota, actualizando además el estado `activo` de la mascota (tocando `cita` y `mascota`).
- **Parámetros:** `p_codigo_mascota`, `p_codigo_cita`, `p_fecha`, `p_hora`, `p_diagnostico`, `p_codigo_veterinario`.
- **Validaciones y errores:** Lanza excepción (`RAISE EXCEPTION`) si la fecha es anterior a `CURRENT_DATE`, si el diagnóstico viene vacío o si `p_codigo_mascota` no existe en `mascota`, abortando la operación sin dejar datos inconsistentes.
- **Comprobación:** Ejecutado con mascota `103` y fecha futura dentro de una transacción de prueba (`BEGIN` / `CALL` / `ROLLBACK`), y validado con un `codigo_mascota` inexistente (`999`) que provocó el error esperado.

## 2. `sp_recalcular_totales_citas`
- **Propósito:** Procedimiento administrativo de mantenimiento para resincronizar `mascota.total_citas` contra los registros reales de `cita`.
- **Parámetros:** Ninguno.
- **Comprobación:** Recalcula el conteo de citas por mascota y asigna `0` a las mascotas sin citas registradas.