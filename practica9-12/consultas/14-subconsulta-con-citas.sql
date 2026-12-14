SELECT codigo_mascota, nombre, especie, edad FROM mascota WHERE codigo_mascota IN (SELECT DISTINCT codigo_mascota FROM cita) ORDER BY codigo_mascota ASC;
