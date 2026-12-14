# Creación desde Cero, Vistas y Edición en Lote — Clínica Veterinaria (Parte 2)

## Ejercicio 2.1 · La base desde cero
El script `practica9-12/pruebas/construir-bd.sh` ejecuta `DROP DATABASE IF EXISTS ... WITH (FORCE)` y `CREATE DATABASE`, aplica todas las migraciones numeradas en orden (`Practica_4`, `practica4`, `practica6-8` y `practica9-12/migraciones/01..04*.sql`) y carga los datos.

Conteo de renglones por tabla obtenido al reconstruir la base desde cero:

| Tabla | Renglones |
| :--- | ---: |
| `cita` | 812 |
| `dueno` | 203 |
| `mascota` | 405 |
| `tratamiento` | 300 |
| `veterinario` | 22 |

*(Ejecutado de forma idempotente mediante `docker compose up --abort-on-container-exit --exit-code-from runner`).*

## Ejercicio 2.2 · Vistas
Definidas en `practica9-12/migraciones/01-vistas.sql`, permisos en `04-permisos.sql` y pruebas en `pruebas/prueba-parte4.sql`:

1. **Vista de reporte (`vw_reporte_citas_clinica`):** Oculta la reunión de tres tablas (`cita`, `mascota` y `dueno`).
2. **Vista de seguridad (`vw_duenos_sin_contacto`):** Omite columnas sensibles de contacto de `dueno`. Se revocó `SELECT` sobre `dueno` a `rol_consulta` y se otorgó `SELECT` sobre la vista. Resultado comprobado (`OK [5/6]`): `rol_consulta` consulta `vw_duenos_sin_contacto` con éxito y recibe `insufficient_privilege` al intentar leer `dueno`.
3. **Vista actualizable (`vw_mascotas_activas`):** PostgreSQL **sí la acepta como automáticamente actualizable** (`OK [4/6]`) porque referencia una sola tabla base (`mascota`) sin `DISTINCT`, `GROUP BY`, `HAVING`, `LIMIT`, `UNION`, `WITH` ni funciones de agregación o ventana, y proyecta columnas directas de la tabla base.

## Ejercicio 2.4 · Edición de valores en lote dentro de una transacción
Script: `practica9-12/pruebas/edicion-lote.sql`. En una sola transacción (`BEGIN ... COMMIT`) archiva los tratamientos vencidos en `tratamiento_historico` (`INSERT ... SELECT`), los elimina de `tratamiento` mediante subconsulta (`DELETE`) y marca `mascota.activo = FALSE` a las mascotas sin tratamientos vigentes ni citas futuras (`UPDATE`):

- **Antes:** `tratamiento = 300`, `tratamiento_historico = 0`, **total = 300**.
- **Operaciones ejecutadas:** `INSERT 0 70`, `DELETE 70`, `UPDATE 38`.
- **Después:** `tratamiento = 230`, `tratamiento_historico = 70`, **total = 300**, códigos únicos totales = **300**, duplicados entre tablas = **0** (ningún renglón se perdió ni se duplicó).