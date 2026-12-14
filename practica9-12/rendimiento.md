# Ejercicio 3.3 · Rendimiento

**Dominio:** clínica veterinaria. **Tabla:** `cita_historial`, 300,000 citas sintéticas (misma forma que `cita`: mascota, veterinario, fecha, hora, diagnóstico) para tener volumen. Se genera con `generate_series` en [`pruebas/rendimiento-01-tabla.sql`](pruebas/rendimiento-01-tabla.sql); no toca las tablas reales.

**Consulta con filtro:** las citas de una semana.

```sql
SELECT * FROM cita_historial WHERE fecha BETWEEN '2025-03-01' AND '2025-03-07';
```

Devuelve **1,050 filas** (≈0.35 % de la tabla), es decir, es selectiva y un índice debería ayudar.

> Gestor usado para medir: PostgreSQL 16.15 en local. El contenedor del proyecto usa PostgreSQL 17, así que los tiempos exactos cambian entre máquinas; lo que se compara es el plan y la proporción. Los scripts están en `pruebas/rendimiento-*.sql` y se pueden repetir.

## 1. Plan antes del índice (`pruebas/rendimiento-02-antes.sql`)

```
Gather  (cost=1000.00..6356.66 rows=1006 width=38) (actual time=0.383..19.509 rows=1050 loops=1)
  Workers Planned: 1
  ->  Parallel Seq Scan on cita_historial  (cost=0.00..5256.06 rows=592 width=38) (actual time=0.031..13.611 rows=525 loops=2)
        Filter: ((fecha >= '2025-03-01'::date) AND (fecha <= '2025-03-07'::date))
        Rows Removed by Filter: 149475
        Buffers: shared hit=2609
Planning Time: 0.509 ms
Execution Time: 19.699 ms
```

Lee los 2,609 bloques de la tabla y descarta 299,000 filas para quedarse con 1,050.

## 2. Plan después de `CREATE INDEX` + `ANALYZE` (`pruebas/rendimiento-03-indice.sql`)

```sql
CREATE INDEX idx_cita_historial_fecha ON cita_historial (fecha);
ANALYZE cita_historial;
```

```
Bitmap Heap Scan on cita_historial  (cost=15.04..1996.38 rows=1036 width=38) (actual time=0.287..1.461 rows=1050 loops=1)
  Recheck Cond: ((fecha >= '2025-03-01'::date) AND (fecha <= '2025-03-07'::date))
  Heap Blocks: exact=1050
  ->  Bitmap Index Scan on idx_cita_historial_fecha  (cost=0.00..14.78 rows=1036 width=0) (actual time=0.136..0.136 rows=1050 loops=1)
        Index Cond: ((fecha >= '2025-03-01'::date) AND (fecha <= '2025-03-07'::date))
Planning Time: 0.218 ms
Execution Time: 1.551 ms
```

## 3. Qué cambió y cuánto mejoró

| | Antes | Después |
|---|---|---|
| Operador | Parallel Seq Scan (+ Gather) | Bitmap Index Scan → Bitmap Heap Scan |
| Bloques leídos | 2,609 | 1,053 |
| Tiempo de ejecución | 19.699 ms | 1.551 ms |

El tiempo bajó unas **12.7 veces** (19.699 / 1.551). El operador que cambió fue el de acceso a la tabla: dejó de recorrerla completa y ahora usa el índice para saber qué bloques leer. Las filas devueltas son las mismas (1,050), así que el resultado no cambió.

## 4. Consultas que no aprovechan el índice (`pruebas/rendimiento-04-sin-indice.sql`)

**a) Función aplicada a la columna.**

```sql
SELECT * FROM cita_historial
WHERE EXTRACT(MONTH FROM fecha) = 3 AND EXTRACT(YEAR FROM fecha) = 2025;
```

Plan: `Parallel Seq Scan` con `Filter: (EXTRACT(month FROM fecha) = 3 ...)`, 40.404 ms. El índice está sobre `fecha`, no sobre `EXTRACT(MONTH FROM fecha)`; el gestor tendría que calcular la función para cada fila, así que no puede buscar en el árbol. Se arregla reescribiendo como rango (`fecha >= '2025-03-01' AND fecha < '2025-04-01'`) o con un índice sobre la expresión.

**b) Rango muy amplio.**

```sql
SELECT * FROM cita_historial WHERE fecha >= '2022-01-01';
```

Plan: `Seq Scan`, 245,250 filas (82 % de la tabla), 54.460 ms. Aunque hay índice, leer casi toda la tabla por el índice sería más caro que recorrerla en orden; el optimizador elige bien no usarlo.

## 5. Costo del índice (`pruebas/rendimiento-05-costo.sql`)

| Concepto | Valor |
|---|---|
| Tabla (300,000 filas) | 20 MB |
| Índice `idx_cita_historial_fecha` | 2,032 kB (≈10 % de la tabla) |
| Índice de la llave primaria (referencia) | 6,600 kB |
| INSERT de 100,000 filas **con** el índice | 473.981 ms |
| INSERT de 100,000 filas **sin** el índice | 176.302 ms |

Con el índice el INSERT masivo tardó unas **2.7 veces más**, porque cada fila nueva también se escribe en el árbol. Mejora las lecturas selectivas y encarece las escrituras; en una clínica donde las citas se consultan mucho más de lo que se cargan en masa, el cambio vale la pena. En una carga inicial grande conviene crear el índice después de insertar.

*Las medidas se tomaron una vez cada una; en otra máquina los milisegundos serán distintos, pero el cambio de plan (Seq Scan → Bitmap Index Scan) y el orden de magnitud deben repetirse.*
