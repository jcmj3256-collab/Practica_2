#!/bin/sh
# Builds the clinic database from scratch with every versioned script, in order.
# Uses the standard PG* variables (PGHOST, PGUSER, PGPASSWORD, PGDATABASE).
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
P4="$ROOT/Practica_4/Practica4_Archivos"
run() { psql -q -X -v ON_ERROR_STOP=1 -f "$1"; }

( cd "$P4" && run Esquema.sql \
  && run migraciones/dominios.sql \
  && run migraciones/restricciones.sql \
  && run migraciones/ampliacion-raza.sql \
  && run poblar/Poblar.sql )
run "$ROOT/practica4/migraciones/002-referencias.sql"
run "$ROOT/practica6-8/migraciones/004-ficha-cita-legacy.sql"
run "$ROOT/practica6-8/migraciones/005-normaliza-ficha-cita.sql"
for f in "$ROOT"/practica9-12/migraciones/*.sql; do run "$f"; done
echo "Database built."
