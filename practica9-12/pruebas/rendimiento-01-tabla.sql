-- Ejercicio 3.3: tabla de 300,000 citas históricas (datos sintéticos del dominio)
DROP TABLE IF EXISTS cita_historial;
CREATE TABLE cita_historial (
    codigo_cita        integer PRIMARY KEY,
    codigo_mascota     integer NOT NULL,
    codigo_veterinario integer NOT NULL,
    fecha              date    NOT NULL,
    hora               time    NOT NULL,
    diagnostico        text
);

INSERT INTO cita_historial
SELECT g,
       1 + (g * 7) % 405,                                 -- mascotas 1..405
       1 + (g * 13) % 22,                                 -- 22 veterinarios
       DATE '2021-01-01' + (g * 17) % 2000,               -- ~5.5 años de fechas
       TIME '08:00' + ((g * 31) % 600) * INTERVAL '1 minute',
       (ARRAY['Control general','Vacunación','Revisión dental','Desparasitación',
              'Dermatitis','Control de peso'])[1 + g % 6]
FROM generate_series(1, 300000) AS g;
ANALYZE cita_historial;
SELECT COUNT(*) AS filas FROM cita_historial;
