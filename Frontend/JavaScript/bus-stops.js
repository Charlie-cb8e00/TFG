
// Códigos CTMAS ordenados según el recorrido de cada sentido.
const codigosIda = [
  2456, 3421, 3415, 3413, 2528, 3057, 3056, 3066, 3068,
  3064, 3028, 3026, 2962, 2958, 3265, 3005, 3021
];

const codigosVuelta = [
  3021, 2953, 2959, 2961, 2963, 3025, 3027, 3012, 3030,
  3266, 3065, 2518, 3414, 3416, 2512, 2513, 2514, 2476,
  3419, 2472, 2473, 2471, 2470, 2469, 2456
];

document.addEventListener('DOMContentLoaded', async function () {
  const listaParadas = document.getElementById('listaParadas');

  if (!listaParadas) return;

  listaParadas.textContent = 'Cargando paradas...';

  try {
    // Obtener las paradas desde PostgreSQL a través del backend.
    const respuesta = await fetch(
      'http://localhost:8080/api/paradas/linea/4'
    );

    if (!respuesta.ok) {
      throw new Error('Error al obtener las paradas: ' + respuesta.status);
    }

    const paradas = await respuesta.json();

    // Relacionar cada parada con su código CTMAS.
    const paradasPorCodigo = new Map(
      paradas.map(parada => [
        String(parada.codigoCtmas),
        parada
      ])
    );

    const fragment = document.createDocumentFragment();

    const recorridos = [
      {
        titulo: 'Ida: Dos Hermanas → Sevilla',
        codigos: codigosIda
      },
      {
        titulo: 'Vuelta: Sevilla → Dos Hermanas',
        codigos: codigosVuelta
      }
    ];

    recorridos.forEach(function (recorrido) {
      const heading = document.createElement('h2');
      heading.className = 'h6 mb-0 px-3 py-2 bg-light';
      heading.textContent = recorrido.titulo;

      fragment.append(heading);

      recorrido.codigos.forEach(function (codigo, indice) {
        const parada = paradasPorCodigo.get(String(codigo));

        // Si no encontramos el código, continuamos con la siguiente.
        if (!parada) {
          console.warn('No se encontró la parada CTMAS:', codigo);
          return;
        }

        const elemento = document.createElement('article');
        elemento.className = 'stop';
        elemento.style.cursor = 'pointer';
        elemento.setAttribute('role', 'button');
        elemento.setAttribute('tabindex', '0');
        elemento.setAttribute(
          'aria-label',
          `Ver ${parada.nombre} en el mapa`
        );

        // Abrir el mapa centrado en esta parada.
        function abrirEnMapa() {
          window.location.href =
            `map.html?parada=${encodeURIComponent(parada.codigoCtmas)}`;
        }

        elemento.addEventListener('click', abrirEnMapa);

        elemento.addEventListener('keydown', function (evento) {
          if (evento.key === 'Enter' || evento.key === ' ') {
            evento.preventDefault();
            abrirEnMapa();
          }
        });

        const linea = document.createElement('span');
        linea.className = 'stop__line';
        linea.textContent = 'M-132';

        const informacion = document.createElement('span');
        informacion.className = 'stop__info';

        const nombre = document.createElement('strong');
        nombre.className = 'stop__name';
        nombre.textContent = parada.nombre;

        const etiquetas = document.createElement('span');
        etiquetas.className = 'stop__tags';

        const id = document.createElement('span');
        id.className = 'tag';
        id.textContent = `ID ${parada.codigoCtmas}`;

        const orden = document.createElement('span');
        orden.className = 'tag';
        orden.textContent = `Parada ${indice + 1}`;

        etiquetas.append(id, orden);
        informacion.append(nombre, etiquetas);
        elemento.append(linea, informacion);

        fragment.append(elemento);
      });
    });

    listaParadas.replaceChildren(fragment);

  } catch (error) {
    console.error('Error cargando las paradas:', error);

    listaParadas.textContent =
      'No se pudieron cargar las paradas. Comprueba que el backend está funcionando.';
  }
});
