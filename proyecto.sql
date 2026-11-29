-- Proyecto final. Los datos del catálogo son ficticios y se usan como demostración.
SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS Libros CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS Registro CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS Libros.Autores (
  id_autor INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(80) NOT NULL,
  apellidos VARCHAR(120) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Libros.Libros (
  id_libro INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  titulo VARCHAR(200) NOT NULL,
  paginas SMALLINT UNSIGNED NOT NULL CHECK (paginas > 0),
  fecha_publicacion DATE NOT NULL,
  editorial VARCHAR(120) NOT NULL,
  id_autor INT UNSIGNED NOT NULL,
  CONSTRAINT fk_libro_autor FOREIGN KEY (id_autor) REFERENCES Libros.Autores(id_autor)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Registro.horas (
  id_hora INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  longitud DECIMAL(9,6) NOT NULL CHECK (longitud BETWEEN -180 AND 180),
  latitud DECIMAL(8,6) NOT NULL CHECK (latitud BETWEEN -90 AND 90),
  hora_local DATETIME NOT NULL,
  zona_horaria VARCHAR(100) NOT NULL,
  hora_api VARCHAR(40) NOT NULL
) ENGINE=InnoDB;

START TRANSACTION;
INSERT IGNORE INTO Libros.Autores (id_autor, nombre, apellidos) VALUES
(1, 'Elena', 'Rivas'),
(2, 'Mateo', 'Serrano'),
(3, 'Inés', 'Montoya'),
(4, 'Daniel', 'Castañeda'),
(5, 'Lucía', 'Robles'),
(6, 'Adrián', 'Quiroz'),
(7, 'Clara', 'Benítez'),
(8, 'Pablo', 'Miranda'),
(9, 'Sara', 'Mendoza'),
(10, 'Samuel', 'Medina'),
(11, 'Jimena', 'Lara'),
(12, 'Tomás', 'Mejía'),
(13, 'Laura', 'Pineda'),
(14, 'Bruno', 'Salas'),
(15, 'Irene', 'Soto'),
(16, 'Damián', 'Vega'),
(17, 'Alicia', 'Fuentes'),
(18, 'Martín', 'Paz'),
(19, 'Rocío', 'Ibarra'),
(20, 'Gabriel', 'Acosta'),
(21, 'Noemí', 'Reyes'),
(22, 'Diego', 'Rojas'),
(23, 'Sofía', 'Nava'),
(24, 'Hugo', 'Sanz'),
(25, 'Eva', 'Mora'),
(26, 'Nicolás', 'Solís'),
(27, 'Berta', 'Cruz'),
(28, 'Julián', 'Márquez'),
(29, 'Marina', 'Campos'),
(30, 'Oscar', 'León'),
(31, 'Paula', 'Aguirre'),
(32, 'Emilio', 'Rosales'),
(33, 'Rita', 'Zamora'),
(34, 'Joel', 'Ramos'),
(35, 'Iris', 'Vidal'),
(36, 'Raúl', 'Arenas'),
(37, 'Lidia', 'Beltrán'),
(38, 'Andrés', 'Villalba'),
(39, 'Ana', 'Estrada'),
(40, 'Felipe', 'Carrasco');

INSERT IGNORE INTO Libros.Libros (id_libro, titulo, paginas, fecha_publicacion, editorial, id_autor) VALUES
(1, 'El jardín de las horas', 135, '2014-02-02', 'Estuario', 1),
(2, 'Cartas desde el faro', 142, '2015-03-03', 'Umbral', 2),
(3, 'La casa de las mareas', 149, '2016-04-04', 'Mirador', 3),
(4, 'Las luces de abril', 156, '2017-05-05', 'Alerce', 4),
(5, 'El atlas de los patios', 163, '2018-06-06', 'Estuario', 5),
(6, 'Un invierno de papel', 170, '2019-07-07', 'Umbral', 6),
(7, 'La orilla de los días', 177, '2020-08-08', 'Mirador', 7),
(8, 'Los nombres del agua', 184, '2021-09-09', 'Alerce', 8),
(9, 'Mapa de la lluvia', 191, '2022-10-10', 'Estuario', 9),
(10, 'Las huellas del viento', 198, '2023-11-11', 'Umbral', 10),
(11, 'Cuaderno de un viajero', 205, '2024-12-12', 'Mirador', 11),
(12, 'La penúltima estación', 212, '2013-01-13', 'Alerce', 12),
(13, 'La ciudad de los portales', 219, '2014-02-14', 'Estuario', 13),
(14, 'Un hilo en la niebla', 226, '2015-03-15', 'Umbral', 14),
(15, 'El reloj de arena azul', 233, '2016-04-16', 'Mirador', 15),
(16, 'Las colinas del sur', 240, '2017-05-17', 'Alerce', 16),
(17, 'Una voz en la ventana', 247, '2018-06-18', 'Estuario', 17),
(18, 'Los balcones de junio', 254, '2019-07-19', 'Umbral', 18),
(19, 'El puente del regreso', 261, '2020-08-20', 'Mirador', 19),
(20, 'La brújula de sal', 268, '2021-09-21', 'Alerce', 20),
(21, 'La memoria del trigo', 275, '2022-10-22', 'Estuario', 21),
(22, 'De paso por la sierra', 282, '2023-11-23', 'Umbral', 22),
(23, 'Diario de una luciérnaga', 129, '2024-12-24', 'Mirador', 23),
(24, 'Las islas del silencio', 136, '2013-01-25', 'Alerce', 24),
(25, 'El vuelo del alcatraz', 143, '2014-02-26', 'Estuario', 25),
(26, 'Un puerto en el desierto', 150, '2015-03-27', 'Umbral', 26),
(27, 'La música del mercado', 157, '2016-04-01', 'Mirador', 27),
(28, 'Los caminos del cobre', 164, '2017-05-02', 'Alerce', 28),
(29, 'Flores para un domingo', 171, '2018-06-03', 'Estuario', 29),
(30, 'La sombra del nogal', 178, '2019-07-04', 'Umbral', 30),
(31, 'Los mapas de la abuela', 185, '2020-08-05', 'Mirador', 31),
(32, 'La última linterna', 192, '2021-09-06', 'Alerce', 32),
(33, 'El verano de los patios', 199, '2022-10-07', 'Estuario', 33),
(34, 'El cuarto de los espejos', 206, '2023-11-08', 'Umbral', 34),
(35, 'Las semillas del bosque', 213, '2024-12-09', 'Mirador', 35),
(36, 'Una tarde en la azotea', 220, '2013-01-10', 'Alerce', 36),
(37, 'El centro del laberinto', 227, '2014-02-11', 'Estuario', 37),
(38, 'La ruta de los cometas', 234, '2015-03-12', 'Umbral', 38),
(39, 'Las cartas del invierno', 241, '2016-04-13', 'Mirador', 39),
(40, 'La biblioteca de la niebla', 248, '2017-05-14', 'Alerce', 40),
(41, 'El río de los jueves', 255, '2018-06-15', 'Estuario', 1),
(42, 'El eco del campanario', 262, '2019-07-16', 'Umbral', 2);
COMMIT;
