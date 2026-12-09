#!/bin/sh
# Runs every query in practica9-12/consultas/ (fails on the first error) and
# checks one known result: the sample data holds 405 pets.
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
for f in "$ROOT"/practica9-12/consultas/*.sql; do
  echo "== $(basename "$f")"
  psql -q -X -v ON_ERROR_STOP=1 -f "$f"
done
n=$(psql -X -At -c "SELECT COUNT(*) FROM mascota")
if [ "$n" != "405" ]; then echo "FAIL: expected 405 pets, got $n"; exit 1; fi
echo "All queries ran; pet count check passed (405)."
