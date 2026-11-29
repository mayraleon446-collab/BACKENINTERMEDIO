const select = (id) => document.getElementById(id);

async function request(url, method = 'GET') {
  const response = await fetch(url, { method });
  const data = await response.json();
  if (!response.ok) throw new Error(data.error);
  return data;
}

async function loadBooks(url) {
  const status = select('book-status');
  const table = select('books');
  table.hidden = true;
  status.textContent = 'Consultando…';
  try {
    const result = await request(url);
    const books = Array.isArray(result) ? result : [result];
    const rows = books.map((book) => {
      const row = document.createElement('tr');
      for (const field of ['id_libro', 'titulo', 'autor', 'paginas', 'fecha_publicacion', 'editorial']) {
        row.insertCell().textContent = book[field];
      }
      return row;
    });
    table.tBodies[0].replaceChildren(...rows);
    table.hidden = !rows.length;
    status.textContent = `Registros encontrados: ${rows.length}`;
  } catch (error) {
    status.textContent = error.message;
  }
}

async function loadTime(url, method, success) {
  const status = select('time-status');
  const output = select('time-result');
  const buttons = ['location', 'save', 'history'].map(select);
  buttons.forEach((button) => { button.disabled = true; });
  output.hidden = true;
  status.textContent = 'Consultando…';
  try {
    const data = await request(url, method);
    output.textContent = JSON.stringify(data, null, 2);
    output.hidden = false;
    status.textContent = success;
  } catch (error) {
    status.textContent = error.message;
  } finally {
    buttons.forEach((button) => { button.disabled = false; });
  }
}

select('all').onclick = () => loadBooks('/api/libros');
select('find').onsubmit = (event) => {
  event.preventDefault();
  loadBooks('/api/libros/' + select('id').value);
};
select('location').onclick = () => loadTime('/api/ubicacion', 'GET', 'Ubicación y hora recibidas.');
select('save').onclick = () => loadTime('/api/horas', 'POST', 'Hora guardada.');
select('history').onclick = () => loadTime('/api/horas', 'GET', 'Historial de horas.');
loadBooks('/api/libros');
