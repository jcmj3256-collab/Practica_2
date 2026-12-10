#!/bin/sh
# Builds the clinic database from scratch with DROP/CREATE DATABASE,
# runs every versioned migration in order, loads data, and prints row counts.
# Uses standard PG* variables (PGHOST, PGUSER, PGPASSWORD, PGDATABASE).
set -eu

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
P4="$ROOT/Practica_4/Practica4_Archivos"
TARGET_DB="${PGDATABASE:-clinica_veterinaria}"

# 1. Borrar y volver a crear la base conectándose a la base de mantenimiento 'postgres'
psql -q -X -v ON_ERROR_STOP=1 -d postgres <<SQL
DROP DATABASE IF EXISTS ${TARGET_DB} WITH (FORCE);
CREATE DATABASE ${TARGET_DB};
SQL

run() { psql -q -X -v ON_ERROR_STOP=1 -d "$TARGET_DB" -f "$1"; }

# 2. Esquema base, migraciones y carga de datos en orden
( cd "$P4" && run Esquema.sql \
  && run migraciones/dominios.sql \
  && run migraciones/restricciones.sql \
  && run migraciones/ampliacion-raza.sql \
  && run poblar/Poblar.sql )

run "$ROOT/practica4/migraciones/002-referencias.sql"
run "$ROOT/practica6-8/migraciones/004-ficha-cita-legacy.sql"
run "$ROOT/practica6-8/migraciones/005-normaliza-ficha-cita.sql"
for f in "$ROOT"/practica9-12/migraciones/*.sql; do run "$f"; done

# 3. Conteo de renglones por tabla
psql -X -v ON_ERROR_STOP=1 -d "$TARGET_DB" <<'SQL'
SELECT 'dueno' AS tabla, COUNT(*) AS renglones FROM dueno
UNION ALL SELECT 'mascota', COUNT(*) FROM mascota
UNION ALL SELECT 'veterinario', COUNT(*) FROM veterinario
UNION ALL SELECT 'cita', COUNT(*) FROM cita
UNION ALL SELECT 'tratamiento', COUNT(*) FROM tratamiento
ORDER BY tabla;
SQL

echo "Database built."
