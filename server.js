import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';
import { pathToFileURL } from 'node:url';

const catalogue = `SELECT l.id_libro, l.titulo, l.paginas, l.fecha_publicacion,
  l.editorial, a.id_autor, CONCAT(a.nombre, ' ', a.apellidos) AS autor
  FROM Libros.Libros AS l JOIN Libros.Autores AS a ON l.id_autor = a.id_autor`;

const files = {
  '/': ['index.html', 'text/html'],
  '/app.js': ['app.js', 'text/javascript'],
  '/style.css': ['style.css', 'text/css'],
};

class HttpError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

async function readApi(fetchApi, endpoint, name) {
  try {
    const response = await fetchApi(endpoint, { signal: AbortSignal.timeout(8000) });
    if (!response.ok) throw new Error('Respuesta HTTP inválida');
    return await response.json();
  } catch {
    throw new HttpError(502, 'No fue posible consultar ' + name + '.');
  }
}

async function getLocation(fetchApi, key) {
  if (!key) throw new HttpError(503, 'Configura IPAPI_KEY en el archivo .env.');
  const endpoint = new URL('https://api.ipapi.com/api/check');
  endpoint.searchParams.set('access_key', key);
  const data = await readApi(fetchApi, endpoint, 'IPAPI');
  if (data?.success === false) {
    throw new HttpError(502, 'IPAPI rechazó la consulta. Revisa la clave y el límite de solicitudes.');
  }
  const { latitude, longitude, city, country_name } = data ?? {};
  if (!Number.isFinite(latitude) || Math.abs(latitude) > 90 ||
      !Number.isFinite(longitude) || Math.abs(longitude) > 180) {
    throw new HttpError(502, 'IPAPI no devolvió coordenadas válidas.');
  }

  const timeEndpoint = new URL('https://timeapi.io/api/v1/time/current/coordinate');
  timeEndpoint.searchParams.set('latitude', latitude);
  timeEndpoint.searchParams.set('longitude', longitude);
  const clock = await readApi(fetchApi, timeEndpoint, 'TimeAPI');
  const dateTime = clock?.date_time ?? clock?.dateTime;
  const timeZone = clock?.timezone ?? clock?.timeZone;
  if (typeof timeZone !== 'string' || !timeZone || timeZone.length > 100 ||
      typeof dateTime !== 'string' || !/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d{1,7})?(?:Z|[+-]\d{2}:\d{2})?$/.test(dateTime) ||
      !Number.isFinite(Date.parse(dateTime.slice(0, 19) + 'Z'))) {
    throw new HttpError(502, 'TimeAPI no devolvió una hora local válida.');
  }
  return {
    latitud: latitude, longitud: longitude, ciudad: city ?? null,
    pais: country_name ?? null, zona_horaria: timeZone, hora_api: dateTime,
    hora_local: dateTime.slice(0, 19).replace('T', ' '),
  };
}

export function createApp(db, { fetchApi = fetch, key = process.env.IPAPI_KEY } = {}) {
  return createServer(async (req, res) => {
    const send = (status, data) => {
      res.writeHead(status, { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store' });
      res.end(JSON.stringify(data, null, 2));
    };
    try {
      const path = new URL(req.url, 'http://localhost').pathname;
      if (req.method === 'GET' && Object.hasOwn(files, path)) {
        const [filename, type] = files[path];
        const content = await readFile(new URL('./public/' + filename, import.meta.url));
        res.writeHead(200, { 'Content-Type': type + '; charset=utf-8' });
        return res.end(content);
      }

      if (req.method === 'GET' && path === '/api/libros') {
        const [rows] = await db.execute(catalogue + ' ORDER BY l.id_libro');
        return send(200, rows);
      }
      const book = /^\/api\/libros\/([^/]+)$/.exec(path);
      if (req.method === 'GET' && book) {
        const id = Number(book[1]);
        if (!/^\d+$/.test(book[1]) || !Number.isSafeInteger(id) || id < 1 || id > 4294967295) {
          throw new HttpError(400, 'Ingresa un ID entero positivo válido.');
        }
        const [[row]] = await db.execute(catalogue + ' WHERE l.id_libro = ?', [id]);
        if (!row) throw new HttpError(404, 'Libro no encontrado.');
        return send(200, row);
      }
      if (req.method === 'GET' && path === '/api/ubicacion') {
        return send(200, await getLocation(fetchApi, key));
      }
      if (req.method === 'POST' && path === '/api/horas') {
        const location = await getLocation(fetchApi, key);
        const { longitud, latitud, hora_local, zona_horaria, hora_api } = location;
        const [result] = await db.execute(
          'INSERT INTO Registro.horas (longitud, latitud, hora_local, zona_horaria, hora_api) VALUES (?, ?, ?, ?, ?)',
          [longitud, latitud, hora_local, zona_horaria, hora_api],
        );
        return send(201, { id_hora: result.insertId, ...location });
      }
      if (req.method === 'GET' && path === '/api/horas') {
        const [rows] = await db.execute('SELECT * FROM Registro.horas ORDER BY id_hora DESC LIMIT 50');
        return send(200, rows);
      }
      throw new HttpError(404, 'Ruta no encontrada.');
    } catch (error) {
      if (!(error instanceof HttpError)) console.error(error.code ?? 'Error interno');
      send(error.status ?? 500, { error: error.status ? error.message : 'Error al consultar la base de datos.' });
    }
  });
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const { createPool } = await import('mysql2/promise');
  const db = createPool({
    host: process.env.DB_HOST ?? '127.0.0.1',
    port: Number(process.env.DB_PORT ?? 3306),
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    charset: 'utf8mb4',
    dateStrings: true,
  });
  try {
    await db.query('SELECT 1 FROM Libros.Libros LIMIT 1');
    await db.query('SELECT 1 FROM Registro.horas LIMIT 1');
    const port = Number(process.env.PORT ?? 3000);
    createApp(db).listen(port, '127.0.0.1', () => console.log(`MySQL conectado. Abre http://localhost:${port}`));
  } catch (error) {
    console.error('Revisa .env, el servicio MySQL y la importación de proyecto.sql.', error.code ?? '');
    await db.end();
    process.exitCode = 1;
  }
}
