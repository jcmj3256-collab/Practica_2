#!/bin/sh
set -eu
export PAGER=cat

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TARGET_DB="${PGDATABASE:-clinica_veterinaria}"

echo "=== Parte 3: Consultas SQL ==="
for f in "$ROOT"/practica9-12/consultas/*.sql; do
  echo "== $(basename "$f") =="
  psql -X -v ON_ERROR_STOP=1 -d "$TARGET_DB" -f "$f" > /tmp/q.out
  head -n 10 /tmp/q.out
  tail -n 2 /tmp/q.out
done

n=$(psql -X -At -d "$TARGET_DB" -c "SELECT COUNT(*) FROM mascota")
if [ "$n" != "405" ]; then
  echo "FAIL: expected 405 pets, got $n"
  exit 1
fi
echo "OK: pet count check passed (405)."

echo "=== Parte 4: Pruebas de vistas, disparadores, procedimientos y permisos ==="
psql -X -v ON_ERROR_STOP=1 -d "$TARGET_DB" -f "$ROOT/practica9-12/pruebas/prueba-parte4.sql"

echo "=== Parte 2 (Ej. 2.4): Edición en lote dentro de transacción ==="
psql -X -v ON_ERROR_STOP=1 -d "$TARGET_DB" -f "$ROOT/practica9-12/pruebas/edicion-lote.sql"

echo "ALL CHECKS PASSED."