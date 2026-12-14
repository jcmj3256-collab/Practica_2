CREATE OR REPLACE VIEW vw_reporte_citas_clinica AS
SELECT
  c.codigo_cita,
  c.fecha,
  c.hora,
  m.nombre AS mascota,
  m.especie,
  d.nombre || ' ' || d.apellidos AS dueno,
  c.diagnostico
FROM cita c
INNER JOIN mascota m ON c.codigo_mascota = m.codigo_mascota
INNER JOIN dueno d ON m.codigo_dueno = d.codigo_dueno;

CREATE OR REPLACE VIEW vw_duenos_sin_contacto AS
SELECT
  codigo_dueno,
  nombre,
  apellidos
FROM dueno;

CREATE OR REPLACE VIEW vw_mascotas_activas AS
SELECT
  codigo_mascota,
  nombre,
  especie,
  edad,
  activo
FROM mascota
WHERE activo = TRUE;
