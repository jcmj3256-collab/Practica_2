# Disparadores — Clínica Veterinaria

## 1. Disparador `BEFORE`: Rechazo de citas en fecha pasada (`trg_validar_cita_before`)
- **Regla del dominio:** No se permite agendar o reprogramar una cita médica en una fecha anterior a la fecha actual (`CURRENT_DATE`).
- **Por qué no basta `CHECK`, `UNIQUE` o `FK`:** Una restricción `CHECK` en PostgreSQL no permite referencias dinámicas a `CURRENT_DATE` como regla de validación continua y `UNIQUE`/`FK` no evalúan comparaciones temporales.
- **Granularidad:** Por fila (`FOR EACH ROW`), porque evalúa la fecha específica de cada cita insertada o actualizada.
- **Prueba donde actúa:** Insertar una cita con fecha `'2020-01-01'` dispara la excepción `Regla de negocio: no se puede registrar una cita en una fecha pasada` y aborta la inserción.
- **Prueba donde no actúa:** Insertar una cita con fecha `CURRENT_DATE + 1` cumple la regla y permite continuar.
- **Impacto en carga masiva (100,000 filas):** Al ejecutarse por fila, añade 100,000 invocaciones de función PL/pgSQL; en cargas históricas legítimas conviene deshabilitar temporalmente el disparador o validar en lote.

## 2. Disparador `AFTER`: Auditoría de cambios en `mascota` (`trg_auditar_mascota_after`)
- **Regla del dominio:** Toda actualización o eliminación en `mascota` debe quedar registrada en `auditoria_clinica` con usuario, marca de tiempo y detalle del cambio.
- **Por qué no basta `CHECK`, `UNIQUE` o `FK`:** Ninguna de esas restricciones registra eventos históricos ni escribe en una bitácora de auditoría al ocurrir un `UPDATE` o `DELETE`.
- **Granularidad:** Por fila (`FOR EACH ROW`), para capturar `OLD` y `NEW` de cada mascota afectada.
- **Prueba donde actúa:** Actualizar `edad` o `activo` en `mascota` inserta un registro en `auditoria_clinica` con la transición `OLD -> NEW`.
- **Prueba donde no actúa:** Una consulta `SELECT` o un `INSERT` no activan `trg_auditar_mascota_after`.
- **Impacto en carga masiva (100,000 filas):** Genera 100,000 inserciones adicionales en `auditoria_clinica`, incrementando I/O y tamaño de tabla de auditoría.

## 3. Disparador de dato derivado: `total_citas` en `mascota` (`trg_mantener_total_citas`)
- **Regla del dominio:** Mantener sincronizada la columna `mascota.total_citas` ante altas, bajas o reasignaciones de mascota en `cita`.
- **Justificación de guardar el dato derivado:** Evita repetir agregaciones (`COUNT` con `JOIN`) en consultas frecuentes de resumen clínico de mascotas cuando el volumen de citas crece.
- **Por qué no basta `CHECK`, `UNIQUE` o `FK`:** Esas restricciones validan dominio, unicidad o integridad referencial, pero no calculan ni actualizan contadores agregados entre tablas.
- **Granularidad:** Por fila (`FOR EACH ROW`), ajustando en `+1` o `-1` según `NEW.codigo_mascota` y `OLD.codigo_mascota`.
- **Prueba donde actúa:** Insertar o borrar una fila en `cita` incrementa o decrementa `mascota.total_citas` de la mascota correspondiente.
- **Prueba donde no actúa:** Actualizar columnas de `cita` distintas de `codigo_mascota` (por ejemplo `diagnostico` o `hora`) no altera `total_citas`.
- **Impacto en carga masiva (100,000 filas):** Ejecuta hasta 100,000 `UPDATE` sobre `mascota`, pudiendo generar contención de filas si muchas citas apuntan a la misma mascota en paralelo.