SELECT codigo_mascota, nombre, especie, edad FROM mascota WHERE edad >= ALL (SELECT edad FROM mascota);
