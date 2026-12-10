# Portabilidad a un Segundo Gestor — Clínica Veterinaria (Ejercicio 2.3)

- **Gestor principal:** PostgreSQL 17
- **Segundo gestor probado:** SQLite 3 (también se documenta el comportamiento silencioso de `||` en MySQL/MariaDB)

## 1. Cambios necesarios en el esquema (PostgreSQL → SQLite)

| Elemento en PostgreSQL | Cambio para SQLite 3 | Estándar ANSI o extensión | Motivo |
| :--- | :--- | :--- | :--- |
| `CREATE DOMAIN ... CHECK (...)` | Mover la validación `CHECK (...)` directamente a cada columna en `CREATE TABLE` | Estándar ANSI (`CREATE DOMAIN`), pero no soportado por SQLite | SQLite no implementa dominios nombrados |
| `SERIAL PRIMARY KEY` | `INTEGER PRIMARY KEY AUTOINCREMENT` | Extensión de PostgreSQL (`SERIAL`) | En SQLite el autoincremento requiere `INTEGER PRIMARY KEY` |
| `BOOLEAN DEFAULT TRUE` | `INTEGER NOT NULL DEFAULT 1 CHECK (activo IN (0, 1))` | Estándar ANSI (`BOOLEAN`) | SQLite almacena booleanos como enteros `0` y `1` |
| `DATE`, `TIME`, `TIMESTAMPTZ` | `TEXT` en formato ISO-8601 (`YYYY-MM-DD`, `HH:MM:SS`) | Estándar ANSI | SQLite no tiene tipo de fecha/hora nativo; las cadenas ISO-8601 preservan el orden lexicográfico |
| Claves foráneas activas por defecto | Ejecutar `PRAGMA foreign_keys = ON;` al abrir la conexión | Extensión de SQLite (`PRAGMA`) | En SQLite las llaves foráneas vienen desactivadas por defecto |
| `ALTER TABLE ... ADD COLUMN IF NOT EXISTS` | Omitir `IF NOT EXISTS` en `ADD COLUMN` | Extensión de PostgreSQL | SQLite no acepta `IF NOT EXISTS` en `ALTER TABLE ADD COLUMN` |

## 2. Ejecución de 5 consultas del proyecto en SQLite 3

| # | Archivo de consulta | Cambio requerido en SQLite | Estándar o extensión | ¿Coincidieron resultados? |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `01-mascotas-ordenadas.sql` (`ORDER BY especie ASC, nombre ASC`) | Ninguno (se ejecutó idéntica) | Estándar ANSI | Sí, mismas filas y mismo orden |
| 2 | `03-mascotas-like.sql` (`WHERE nombre ILIKE 'm%'`) | Cambiar `ILIKE 'm%'` por `LOWER(nombre) LIKE 'm%'` | `ILIKE` es extensión de PostgreSQL; `LOWER(...) LIKE` es estándar ANSI | Sí, tras el cambio devolvió las mismas filas |
| 3 | `12-join-historial-citas.sql` (`d.nombre \|\| ' ' \|\| d.apellidos`) | Ninguno en SQLite (soporta `\|\|`). *Nota:* en MySQL/MariaDB sin `PIPES_AS_CONCAT`, `\|\|` no da error y devuelve `0` en lugar de concatenar; ahí debe reescribirse como `CONCAT(d.nombre, ' ', d.apellidos)` | `\|\|` es estándar ANSI; `CONCAT()` con múltiples argumentos es extensión común | Sí, en SQLite devolvió los nombres completos exactos |
| 4 | `18-conjuntos-except-sin-tratamiento.sql` (`EXCEPT`) | Ninguno (SQLite soporta `EXCEPT` directamente) | Estándar ANSI | Sí, mismos `codigo_mascota` sin tratamiento |
| 5 | `25-analitica-cte-ranking-edad.sql` (`WITH` + `RANK() OVER (...)`) | Ninguno (soportado desde SQLite 3.25) | Estándar ANSI (SQL:2003) | Sí, mismo ranking por edad |

## 3. Conclusión de portabilidad
- Las consultas escritas en **ANSI SQL** (`JOIN`, `ORDER BY`, `EXCEPT`, `WITH`, `RANK() OVER`) corrieron sin cambios en ambos gestores y devolvieron exactamente los mismos resultados.
- Las extensiones propias de PostgreSQL (`ILIKE`, `SERIAL`, `ADD COLUMN IF NOT EXISTS`) y las características no implementadas por SQLite (`CREATE DOMAIN`, `BOOLEAN` nativo) requirieron adaptación explícita.
- El riesgo más delicado al portar a MySQL/MariaDB es el operador `||`, porque **no produce error de sintaxis** y devuelve `0` silenciosamente al evaluarse como `OR` lógico.