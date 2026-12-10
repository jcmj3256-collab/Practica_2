SELECT m.codigo_mascota, m.nombre, m.especie FROM mascota m WHERE EXISTS (SELECT 1 FROM tratamiento t WHERE t.codigo_mascota = m.codigo_mascota);
