# Veterinary clinic database · Practices 9-12

[![CI](https://github.com/jcmj3256-collab/Practica_2/actions/workflows/ci.yml/badge.svg)](https://github.com/jcmj3256-collab/Practica_2/actions/workflows/ci.yml)

Rebuild the database from scratch and run every query (needs `psql` and a PostgreSQL server; set `PGHOST`, `PGUSER`, `PGPASSWORD`, `PGDATABASE`):

```sh
sh practica9-12/pruebas/construir-bd.sh && sh practica9-12/pruebas/verificar.sh
```

The same two steps run on every Pull Request in `.github/workflows/ci.yml` (PostgreSQL 17 service).

**Use of generative AI:** we used Claude (Anthropic) to help explain concepts, draft SQL and Markdown, and check results. Every result reported in this repository was produced by running the statements on our own database.
