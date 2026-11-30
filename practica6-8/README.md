# Practices 6-8: Veterinary Clinic

Run this from the `practica6-8` folder (only Docker is required):

```bash
docker compose run --rm consultas
```

You should see the 13 queries in order, each with its question, relational algebra expression and result, ending with `Todas las consultas terminaron sin errores.`

## What the command does

1. Starts PostgreSQL 17 and, on an empty volume, builds the schema, loads the Practice 4-5 data and runs migrations 004 and 005 (see `db/init.sh`).
2. Regenerates the RelaX group in `relax/grupo.txt` from the database.
3. Runs the SQL files in `consultas/` on the sample used by RelaX.

Stop the database with `docker compose down`. Data survives in a volume; to rebuild from scratch use `docker compose down -v`.

Test credentials are in `.env.example`. Copying it is optional.

## Assigned project

For this practice the assigned project is `gabrielhuav/Seismic_Data_Geosciences`. Earlier practices used `Seismic-Data-Visualization-System`.

## Use of generative AI

Generative AI was used to help draft and review the documents and the container files. The team reviewed the content.

## Clean clone test

| Tested by | Date | Commit | Result |
| --- | --- | --- | --- |
| Fernando García Verduzco | 2026-11-29 | bacc291 | Todas las consultas terminaron sin errores. |
