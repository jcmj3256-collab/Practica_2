SELECT codigo_mascota, nombre, especie, edad FROM mascota WHERE edad > ANY (SELECT edad FROM mascota WHERE especie = 'Gato') ORDER BY edad ASC;
