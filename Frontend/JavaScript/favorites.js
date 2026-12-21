const API_BASE_URL = 'http://localhost:8080/api';
const USUARIO_ID = 1;

document.addEventListener('DOMContentLoaded', async function () {
  const contenedor = document.getElementById('listaFavoritos');
  if (!contenedor) return;

  contenedor.textContent = 'Cargando paradas favoritas...';

  try {
    const respuesta = await fetch(`${API_BASE_URL}/favoritos/${USUARIO_ID}`);
    if (!respuesta.ok) {
      throw new Error('Error al cargar favoritos: ' + respuesta.status);
    }

    const favoritos = await respuesta.json();

    if (!Array.isArray(favoritos) || favoritos.length === 0) {
      const vacio = document.createElement('p');
      vacio.className = 'p-3 text-secondary mb-0';
      vacio.textContent = 'Aún no tienes paradas favoritas. Marca alguna desde Paradas.';
      contenedor.replaceChildren(vacio);
      return;
    }

    const fragment = document.createDocumentFragment();

    favoritos.forEach(function (fav) {
      const enlace = document.createElement('a');
      enlace.className = 'stop';
      enlace.href = fav.codigoCtmas != null
        ? `map.html?parada=${encodeURIComponent(fav.codigoCtmas)}`
        : 'stops.html';

      const codigo = document.createElement('span');
      codigo.className = 'stop__line';
      codigo.textContent = fav.codigoCtmas != null ? String(fav.codigoCtmas) : '★';

      const info = document.createElement('span');
      info.className = 'stop__info';

      const nombre = document.createElement('strong');
      nombre.className = 'stop__name';
      nombre.textContent = fav.nombre;

      const tags = document.createElement('span');
      tags.className = 'stop__tags';

      const lineas = Array.isArray(fav.lineas) ? fav.lineas : [];
      if (lineas.length > 0) {
        lineas.forEach(function (nombreLinea) {
          const tag = document.createElement('span');
          tag.className = 'tag';
          tag.textContent = nombreLinea;
          tags.append(tag);
        });
      } else {
        const tag = document.createElement('span');
        tag.className = 'tag';
        tag.textContent = 'Favorita';
        tags.append(tag);
      }

      info.append(nombre, tags);
      enlace.append(codigo, info);
      fragment.append(enlace);
    });

    contenedor.replaceChildren(fragment);
  } catch (error) {
    console.error('Error cargando favoritos:', error);
    const aviso = document.createElement('p');
    aviso.className = 'p-3 text-secondary mb-0';
    aviso.textContent = 'No se pudieron cargar las paradas favoritas.';
    contenedor.replaceChildren(aviso);
  }
});