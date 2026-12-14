# Assigned project · Seismic Data Geosciences

## Run and verify

- **Tested environment.** The updated system is a static web application: Python 3 `http.server` to serve `system/dist`, any current browser, and the in-browser SQL explorer, which runs SQLite through sql.js 1.13.0 in a Web Worker. No database server, Docker or API key is needed. The original system from Partial 1 ran with Docker, PHP and PostgreSQL.
- **Setup.**
  ```sh
  git clone https://github.com/FERVERDZ18/Seismic_Data_Geosciences.git
  cd Seismic_Data_Geosciences
  git checkout v1.0-mejoras-parcial3
  python -m http.server 8000 --bind 127.0.0.1 --directory system/dist
  # Open http://127.0.0.1:8000/ and go to SQL explorer
  ```
- **Submitted revision.** [Fork at tag `v1.0-mejoras-parcial3`](https://github.com/FERVERDZ18/Seismic_Data_Geosciences/tree/v1.0-mejoras-parcial3), built on upstream revision [`61bdf73`](https://github.com/gabrielhuav/Seismic_Data_Geosciences/commit/61bdf73). Additional work is in a [second fork](https://github.com/jcmj3256-collab/Seismic_Data_Geosciences) (see Partial 3).
- **Public demo.** The application has no backend: every feature, including SQL, runs locally in the browser after serving `system/dist`.

<p>
  <a href="#partial-1"><img alt="See Partial 1" src="https://img.shields.io/badge/Partial%201-6F1D46?style=for-the-badge"></a>
  <a href="#partial-2"><img alt="See Partial 2" src="https://img.shields.io/badge/Partial%202-6F1D46?style=for-the-badge"></a>
  <a href="#partial-3"><img alt="See Partial 3" src="https://img.shields.io/badge/Partial%203-6F1D46?style=for-the-badge"></a>
  <a href="../README.md"><img alt="Back to the portfolio" src="https://img.shields.io/badge/Portfolio-116466?style=for-the-badge"></a>
</p>

## Partial 1

- **Download.** The original warehouse is [gabrielhuav/Seismic-Data-Visualization-System](https://github.com/gabrielhuav/Seismic-Data-Visualization-System), reviewed at revision [`8569667`](https://github.com/gabrielhuav/Seismic-Data-Visualization-System/commit/8569667). Team [fork](https://github.com/FERVERDZ18/Seismic-Data-Visualization-System).
- **Original reading.** Villa Vargas, J. M., Hurtado Avilés, G., & Climent Hernández, J. A. (2026). Cuando México tiembla: la historia contada por los datos. *AZCATL Revista de Divulgación en Ciencias, Ingeniería e Innovación, 4*(6), 28–33. https://doi.org/10.24275/AZC2026E1004
  - **Problem.** Seismic records from Mexico's National Seismological Service (SSN) are technical and hard to interpret for a general audience.
  - **Data and model.** The system turns SSN records into open visualizations (PHP, JavaScript, Docker and PostgreSQL) and joins them with INEGI demographic and economic data (2020 Population and Housing Census and 2024 Economic Censuses) in a star schema: `fact_impacto_sismos_imputed` with the dimensions `dim_sismos`, `dim_zonas`, `dim_economia` and `dim_tiempo`.
- **Reconstructed model.** [EER domain model and its correspondence with the published schema](https://github.com/jcmj3256-collab/Practica_2/blob/main/Practica3/proyecto-asignado/comparacion-eer-relacional.pdf).

### Evidence for Partial 1

| Screenshot | What it verifies |
| --- | --- |
| [Original article](docs/img/parcial-1/01-articulo-original.png) | AZCATL article with title, authors and DOI `10.24275/AZC2026E1004` |
| [Original repository and revision](docs/img/parcial-1/02-repositorio-revision.png) | `gabrielhuav/Seismic-Data-Visualization-System` at revision `8569667` |
| [Downloaded folder](docs/img/parcial-1/03-carpeta-descargada.png) | Project cloned and running locally with Docker |
| [Source, data, or schema](docs/img/parcial-1/04-fuente-datos-esquema.png) | PostgreSQL query that ties the repository's data to the article |

## Partial 2

- **Updated article.** Villa Vargas, J. M., & Hurtado Avilés, G. (2026). *A browser-based seismic data observatory for detecting and comparing earthquake sequences across North American catalogues* [Manuscript R3, revision `7bfc8e6`]. [Seismic_CG_manuscript_R3.pdf](https://github.com/gabrielhuav/Seismic_Data_Geosciences/blob/main/paper/manuscript/out/Seismic_CG_manuscript_R3.pdf). Code and data: [gabrielhuav/Seismic_Data_Geosciences](https://github.com/gabrielhuav/Seismic_Data_Geosciences).
  - **What changed.** The local PHP/PostgreSQL warehouse for Mexico (SSN + INEGI) became a browser-based observatory that uses a KD-tree search to detect and compare earthquake sequences across North American catalogues (SSN, USGS ComCat and NRCan): 287,936 source rows in 4 catalogues.
  - **Schema.** The in-memory SQL explorer (`system/dist/sql-explorer.js`) exposes the tables `catalogs`, `records` and `exact_membership`, which support auditing coverage per catalogue, literal magnitude types such as `mww`, and groups of exact copies.
- **Local clones.** Each team member cloned the repository on their own computer (screenshots below).
- **Relational algebra and SQL.** The three queries are in [algebra.md, Exercise 2.3](https://github.com/jcmj3256-collab/Practica_2/blob/main/practica6-8/algebra.md), run in the SQL explorer of the updated system:

  | Query | Question | Relational algebra | Main operator | Result |
  | --- | --- | --- | --- | --- |
  | A · [tree](docs/img/parcial-2/arbol-consulta-a.png) | How many selected rows and represented source rows does each catalogue have? | γ r.catalogue_id, c.label; count(\*)→selected_rows, sum(source_record_count)→represented_source_rows (ρ r (records) ⟕ r.catalogue_id = c.catalogue_id ρ c (catalogs)) | γ (grouping) | `ssn-mx-historical` 242,288 · `usgs-mx-historical` 24,994 · `usgs-na-2020-2025` 14,041 · `nrcan-ca-historical` 6,613 |
  | B · [tree](docs/img/parcial-2/arbol-consulta-b.png) | What are the magnitude and depth statistics per catalogue for `mag_type = 'mww'`? | γ catalogue_id, mag_type; count(\*), sum(source_record_count), avg(mag), min(mag), max(mag), count(depth_km), avg(depth_km) (σ mag_type = 'mww' (records)) | σ (selection, no index on `mag_type`) | `usgs-mx-historical` 437 rows, mean 5.44, 4.5–8.2 · `usgs-na-2020-2025` 660 rows, mean 5.31, 4.4–8.2 |
  | C · [tree](docs/img/parcial-2/arbol-consulta-c.png) | Which members make up the exact-copy groups with more than one source record? | π exact_group_key, record_key, source_record_count, member_key, em.catalogue_id, source_event_id ((σ source_record_count > 1 (records)) ⋈ group_key = exact_group_key ∧ em.representative_key = record_key ρ em (exact_membership)) | ⋈ (join) | 0 rows: the current selection does not collapse exact copies |

  ```sql
  -- A
  SELECT r.catalogue_id, c.label, COUNT(*) AS selected_rows, SUM(r.source_record_count) AS represented_source_rows
  FROM records r LEFT JOIN catalogs c ON r.catalogue_id = c.catalogue_id
  GROUP BY r.catalogue_id, c.label ORDER BY selected_rows DESC;
  -- B
  SELECT catalogue_id, mag_type, COUNT(*) AS selected_rows, SUM(source_record_count) AS represented_source_rows,
         AVG(mag) AS mean_magnitude, MIN(mag) AS min_magnitude, MAX(mag) AS max_magnitude,
         COUNT(depth_km) AS depths_with_km, AVG(depth_km) AS mean_depth_km
  FROM records WHERE mag_type = 'mww' GROUP BY catalogue_id, mag_type;
  -- C
  SELECT r.exact_group_key, r.record_key, r.source_record_count, em.member_key, em.catalogue_id, em.source_event_id
  FROM records r INNER JOIN exact_membership em
    ON em.group_key = r.exact_group_key AND em.representative_key = r.record_key
  WHERE r.source_record_count > 1;
  ```

  Query C uses only selection, join and projection, which RelaX supports; A and B add grouping (γ), evaluated in the observatory's SQL engine.
- **Relational model or normalization.** [normalizacion.md](https://github.com/jcmj3256-collab/Practica_2/blob/main/practica6-8/normalizacion.md):

  | Table | Candidate keys | Normal form | Retained dependencies | Reason |
  | --- | --- | --- | --- | --- |
  | `catalogs` | `catalogue_id` | BCNF | None | Clean dimension without redundancy |
  | `records` | `row_no`, `record_key` | 2NF | `catalogue_id → provider, identifier_kind`; `time → year`; `exact_group_key → source_record_count` | Filters and groups in memory without joining `catalogs` or recomputing the year |
  | `exact_membership` | `member_key`; `(catalogue_id, source_event_id)` | 2NF | `group_key → representative_key` | Finds each group's representative without another query |

  The database is rebuilt in memory for each session and is read-only, so these retained dependencies cause no update anomalies and speed up analysis.
- **Proposed improvements.** [Issues in the team fork](https://github.com/FERVERDZ18/Seismic_Data_Geosciences/issues):
  1. **Indexes on `records(mag_type)` and `records(catalogue_id, year)`.** Limitation: filtering by magnitude type, or by catalogue and year, scans the whole `records` table (query B is a full scan). Verification: compare the query plan and time of query B before and after.
  2. **Metadata quality view `vw_calidad_catalogos`.** Limitation: checking how complete `mag_type` and `depth_km` are per catalogue needs repetitive manual aggregations. Verification: the view must return, in one query, the counts and percentages for the 4 catalogues and add up to 287,936 rows.

### Evidence for Partial 2

| Screenshot | What it verifies |
| --- | --- |
| [Updated article](docs/img/parcial-2/01-articulo-actualizado.png) | Manuscript R3 (`Seismic_CG_manuscript_R3.pdf`, revision `7bfc8e6`) |
| [Repository cloned by FERVERDZ18](docs/img/parcial-2/clon-FERVERDZ18.png) | Repository cloned and open on Fernando García Verduzco's computer |
| [Repository cloned by jcmj3256-collab](docs/img/parcial-2/clon-jcmj3256-collab.png) | Repository cloned and open on José Carlos Muñoz Jaimes's computer |
| [Query A and result](docs/img/parcial-2/consulta-01.png) | Rows per catalogue in the SQL explorer |
| [Query B and result](docs/img/parcial-2/consulta-02.png) | `mww` magnitude statistics in the SQL explorer |
| [Query C and result](docs/img/parcial-2/consulta-03.png) | Exact-copy group members in the SQL explorer |
| [Normalization analysis](docs/img/parcial-2/modelo-o-normalizacion.png) | Normal forms, candidate keys and dependencies |

## Partial 3

- **Implementation.** Both proposals from Partial 2 are implemented in one commit on the team fork, [`7315176`](https://github.com/FERVERDZ18/Seismic_Data_Geosciences/commit/7315176), tagged [`v1.0-mejoras-parcial3`](https://github.com/FERVERDZ18/Seismic_Data_Geosciences/releases/tag/v1.0-mejoras-parcial3). The change is in `createDatabase` in `system/dist/sql-explorer.js`.
  1. **Indexes.** `CREATE INDEX records_mag_type ON records(mag_type);` and `CREATE INDEX records_catalogue_year ON records(catalogue_id, year);`
  2. **Quality view.** `CREATE VIEW vw_calidad_catalogos AS ...` counts, per catalogue, the records without `mag_type` and without `depth_km`, and the percentage of each that is complete.
- **Verification.**
  - Improvement 1. Before, `sqlite_master` listed only two explicit indexes on `records` (`records_catalogue` and `records_year`) and query B scanned all records (`SCAN records`). After, the plan is `SEARCH records USING INDEX records_mag_type (mag_type=?)` and query B runs in 2 ms on 287,936 records. The time before and after was measured with the same index by `node scripts/benchmark_sql_indexes.cjs` (see "Additional work"): median 34.52 ms → 0.63 ms (55x) for the `mww` summary, with identical results.
  - Improvement 2. Before, `SELECT * FROM vw_calidad_catalogos;` failed with `no such table: vw_calidad_catalogos`. After, `SELECT * FROM vw_calidad_catalogos ORDER BY total_registros DESC;` returns, in 295 ms:

    | `catalogue_id` | Total | Without `mag_type` | Without `depth_km` | `mag_type` complete | `depth_km` complete |
    | --- | ---: | ---: | ---: | ---: | ---: |
    | `ssn-mx-historical` | 242,288 | 242,288 | 0 | 0% | 100% |
    | `usgs-mx-historical` | 24,994 | 2 | 24 | 99.99% | 99.9% |
    | `usgs-na-2020-2025` | 14,041 | 0 | 0 | 100% | 100% |
    | `nrcan-ca-historical` | 6,613 | 1 | 6,613 | 99.98% | 0% |

    The totals add up to 287,936 and quantify two limitations described in manuscript R3: the direct SSN catalogue has no magnitude type, and NRCan depths have no documented unit in km.
- **Final models.** The data model did not change; the improvements add indexes and a view to the in-browser database.
- **Demo.** [Submitted revision](https://github.com/FERVERDZ18/Seismic_Data_Geosciences/tree/v1.0-mejoras-parcial3), [complete project demo on YouTube](TODO_YOUTUBE_URL). Analytical queries on the earthquake warehouse from Practices 9–12: [almacen-sismos.md](https://github.com/jcmj3256-collab/Practica_2/blob/practica11-12/practica9-12/almacen-sismos.md).

### Evidence for Partial 3

| Proposed improvement | Implementation | Screenshot | Verification |
| --- | --- | --- | --- |
| [1 · Indexes on `mag_type` and `(catalogue_id, year)`](https://github.com/FERVERDZ18/Seismic_Data_Geosciences/issues/1) | [Commit `7315176`](https://github.com/FERVERDZ18/Seismic_Data_Geosciences/commit/7315176) | [Query B using the new index, 2 ms](docs/img/parcial-3/mejora-01.png) | [Before: 2 indexes, no views](docs/img/parcial-3/mejora-01-antes.png) · [After: new indexes and view](docs/img/parcial-3/mejora-01-despues.png) · [Timed benchmark](docs/img/parcial-3/extra-benchmark.png) |
| [2 · Quality view `vw_calidad_catalogos`](https://github.com/FERVERDZ18/Seismic_Data_Geosciences/issues/2) | [Commit `7315176`](https://github.com/FERVERDZ18/Seismic_Data_Geosciences/commit/7315176) | [View with the 4 catalogues](docs/img/parcial-3/mejora-02.png) | [Before: `no such table`](docs/img/parcial-3/mejora-02-antes.png) |

### Additional work

Beyond the two proposals, we made two more changes to the SQL explorer in a [second fork](https://github.com/jcmj3256-collab/Seismic_Data_Geosciences). They are not part of the submitted tag.

| Change | Commit | Screenshot | Verification |
| --- | --- | --- | --- |
| Index on `mag`, `EXPLAIN QUERY PLAN` allowed in the explorer (read-only), and a reproducible before-and-after script | [`7fbbe89`](https://github.com/jcmj3256-collab/Seismic_Data_Geosciences/commit/7fbbe896f3ceedb82f540850ae2d00124e192cf2) | [Query plan from the explorer](docs/img/parcial-3/extra-explain-plan.png) | [`node scripts/benchmark_sql_indexes.cjs`](docs/img/parcial-3/extra-benchmark.png): 25–55x faster on 262,942 records, identical results |
| IndexedDB cache of the built SQLite snapshot | [`9020ce2`](https://github.com/jcmj3256-collab/Seismic_Data_Geosciences/commit/9020ce2de828c317e3a86b56d9d8f4b8f14464b5) | [Tables opened from the cache](docs/img/parcial-3/extra-cache.png) | [First visit](docs/img/parcial-3/extra-cache-primera-vez.png): reopening a selection took about 0.8 s instead of 2.3 s in Chromium |

All 31 JavaScript test files of the project pass with these changes.

## Contributions and credits

| Team member | Contribution | Evidence |
| --- | --- | --- |
| José Carlos Muñoz Jaimes ([@jcmj3256-collab](https://github.com/jcmj3256-collab)) | Download and local setup, relational algebra and normalization (Practices 6–8), Partial 2 clone; additional work (query plans, benchmark and cache) | [Practica_2](https://github.com/jcmj3256-collab/Practica_2/commits/main) · [second fork](https://github.com/jcmj3256-collab/Seismic_Data_Geosciences/commits/main) |
| Fernando García Verduzco ([@FERVERDZ18](https://github.com/FERVERDZ18)) | Partial 1 and 2 evidence and documentation; Partial 3 indexes and quality view | [Team fork](https://github.com/FERVERDZ18/Seismic_Data_Geosciences/commits/main) · [project page](https://github.com/jcmj3256-collab/Practica_2/tree/main/proyecto-asignado) |

Original project: [Seismic-Data-Visualization-System](https://github.com/gabrielhuav/Seismic-Data-Visualization-System) and [Seismic_Data_Geosciences](https://github.com/gabrielhuav/Seismic_Data_Geosciences) by Gabriel Hurtado Avilés and co-authors; articles "Cuando México tiembla" (AZCATL; Villa Vargas, Hurtado Avilés and Climent Hernández) and manuscript R3 (Villa Vargas and Hurtado Avilés). The catalogues come from SSN, USGS and NRCan, as documented upstream. Generative AI: we used Claude (Anthropic) to help explain concepts, draft SQL and Markdown, check results, and write the additional changes in the second fork, which the team reviewed and tested.
