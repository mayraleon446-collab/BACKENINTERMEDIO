-- Avance 2: conteo y comprobación de la relación 1:N.
SELECT COUNT(*) AS total_autores FROM Libros.Autores;
SELECT COUNT(*) AS total_libros FROM Libros.Libros;
SHOW CREATE TABLE Libros.Libros;
SELECT a.id_autor, a.nombre, a.apellidos, COUNT(*) AS total_libros
FROM Libros.Autores a JOIN Libros.Libros l ON a.id_autor = l.id_autor
GROUP BY a.id_autor, a.nombre, a.apellidos
HAVING COUNT(*) > 1
ORDER BY a.id_autor;

-- Avance 3: las rutas del servidor añaden el nombre del autor con JOIN.
SELECT * FROM Libros.Libros ORDER BY id_libro;
SELECT * FROM Libros.Libros WHERE id_libro = 1;

-- Avance 4: ejecutar después de guardar la hora desde la página.
SHOW CREATE TABLE Registro.horas;
SELECT id_hora, longitud, latitud, hora_local, zona_horaria, hora_api
FROM Registro.horas ORDER BY id_hora DESC LIMIT 10;
