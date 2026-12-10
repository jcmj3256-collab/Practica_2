SELECT m1.nombre AS mascota_1, m2.nombre AS mascota_2, m1.especie FROM mascota m1 INNER JOIN mascota m2 ON m1.especie = m2.especie AND m1.codigo_mascota < m2.codigo_mascota;
