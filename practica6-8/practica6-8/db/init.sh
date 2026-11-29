#!/bin/sh
# Builds the database once, when the volume is empty.
SEED="${SEED:-/seed}"
run() { psql -q -X -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f "$1" || exit 1; }

run "$SEED/p4/Esquema.sql"
run "$SEED/p4/migraciones/dominios.sql"
run "$SEED/p4/migraciones/restricciones.sql"
run "$SEED/p4/migraciones/ampliacion-raza.sql"
( cd "$SEED/p4" && run poblar/Poblar.sql ) || exit 1
run "$SEED/p5/002-referencias.sql"
run "$SEED/p68/004-ficha-cita-legacy.sql"
run "$SEED/p68/005-normaliza-ficha-cita.sql"
