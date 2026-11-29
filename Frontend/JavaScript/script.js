function irA(event, url) {
  window.location.href = url;
}

document.addEventListener('DOMContentLoaded', function () {
  activarAlarmas();
  activarMonedero();
  activarAutenticacion();
});

function activarAlarmas() {
  const contenidoAlarmas = document.querySelector('.content[aria-label="Alarmas configuradas"]');
  const modalEditarElement = document.getElementById('modalEditar');
  const formularioAlarma = document.getElementById('formAlarma');
  if (!contenidoAlarmas || !modalEditarElement || !formularioAlarma) return;

  const STORAGE_KEY = 'geobus_alarmas';
  const modalEditar = bootstrap.Modal.getOrCreateInstance(modalEditarElement);
  const modalEliminarElement = document.getElementById('modalEliminar');
  const modalEliminar = bootstrap.Modal.getOrCreateInstance(modalEliminarElement);
  let alarmaActual = null;

  function leerAlarmas() {
    try {
      const almacenadas = JSON.parse(localStorage.getItem(STORAGE_KEY));
      return Array.isArray(almacenadas) ? almacenadas : null;
    } catch (error) {
      return null;
    }
  }

  function crearAlarmaElemento(alarma) {
    const elemento = document.createElement('div');
    elemento.className = 'alarm';

    const tiempo = document.createElement('span');
    tiempo.className = 'alarm__time';
    tiempo.textContent = alarma.time;

    const info = document.createElement('span');
    info.className = 'alarm__info';

    const nombre = document.createElement('strong');
    nombre.className = 'alarm__name';
    nombre.textContent = alarma.name;

    const parada = document.createElement('strong');
    parada.className = 'alarm__stop';
    parada.textContent = alarma.stop;

    const acciones = document.createElement('span');
    acciones.className = 'alarm__actions';
    const botonEditar = document.createElement('button');
    botonEditar.type = 'button';
    botonEditar.className = 'btn-alarm btn-edit';
    botonEditar.textContent = 'Editar';

    const botonEliminar = document.createElement('button');
    botonEliminar.type = 'button';
    botonEliminar.className = 'btn-alarm btn-delete';
    botonEliminar.textContent = 'Eliminar';

    acciones.append(botonEditar, botonEliminar);
    info.append(nombre, parada, acciones);
    elemento.append(tiempo, info);
    return elemento;
  }

  function notificarCambios() {
    const alarmas = Array.from(contenidoAlarmas.querySelectorAll('.alarm')).map(function (elemento) {
      return {
        time: elemento.querySelector('.alarm__time').textContent,
        name: elemento.querySelector('.alarm__name').textContent,
        stop: elemento.querySelector('.alarm__stop').textContent
      };
    });

    localStorage.setItem(STORAGE_KEY, JSON.stringify(alarmas));
    window.dispatchEvent(new CustomEvent('geobus:alarmas-actualizadas', { detail: alarmas }));
  }

  const alarmasGuardadas = leerAlarmas();
  if (alarmasGuardadas) {
    contenidoAlarmas.replaceChildren();
    alarmasGuardadas.forEach(function (alarma) {
      contenidoAlarmas.append(crearAlarmaElemento(alarma));
    });
  } else {
    const alarmaInicial = document.querySelector('.alarm');
    if (alarmaInicial) {
      notificarCambios();
    }
  }

  document.getElementById('btnNuevaAlarma').addEventListener('click', function () {
    alarmaActual = null;
    formularioAlarma.reset();
    document.getElementById('modalEditarLabel').textContent = 'Añadir alarma';
    document.getElementById('btnConfirmarEditar').textContent = 'Añadir';
    modalEditar.show();
  });

  contenidoAlarmas.addEventListener('click', function (event) {
    const boton = event.target.closest('.btn-edit, .btn-delete');
    if (!boton) return;

    alarmaActual = boton.closest('.alarm');
    if (boton.classList.contains('btn-edit')) {
      document.getElementById('inputTiempoAlarma').value = alarmaActual.querySelector('.alarm__time').textContent;
      document.getElementById('inputNombreAlarma').value = alarmaActual.querySelector('.alarm__name').textContent;
      document.getElementById('inputParadaAlarma').value = alarmaActual.querySelector('.alarm__stop').textContent;
      document.getElementById('modalEditarLabel').textContent = 'Editar alarma';
      document.getElementById('btnConfirmarEditar').textContent = 'Confirmar';
      modalEditar.show();
    } else {
      modalEliminar.show();
    }
  });

  formularioAlarma.addEventListener('submit', function (event) {
    event.preventDefault();
    const nuevoTiempo = document.getElementById('inputTiempoAlarma').value.trim();
    const nuevoNombre = document.getElementById('inputNombreAlarma').value.trim();
    const nuevaParada = document.getElementById('inputParadaAlarma').value.trim();

    if (alarmaActual) {
      alarmaActual.querySelector('.alarm__time').textContent = nuevoTiempo;
      alarmaActual.querySelector('.alarm__name').textContent = nuevoNombre;
      alarmaActual.querySelector('.alarm__stop').textContent = nuevaParada;
    } else {
      contenidoAlarmas.append(crearAlarmaElemento({
        time: nuevoTiempo,
        name: nuevoNombre,
        stop: nuevaParada
      }));
    }

    notificarCambios();
    modalEditar.hide();
  });

  document.getElementById('btnConfirmarEliminar').addEventListener('click', function () {
    if (alarmaActual) {
      alarmaActual.remove();
      notificarCambios();
    }
    modalEliminar.hide();
  });
}

function activarMonedero() {
  const formularioTarjeta = document.getElementById('formTarjeta');
  const listaTarjetas = document.querySelector('.list-group');
  if (!formularioTarjeta || !listaTarjetas) return;

  const modalTarjeta = bootstrap.Modal.getOrCreateInstance(document.getElementById('modalNuevaTarjeta'));
  document.getElementById('btnNuevaTarjeta').addEventListener('click', function () {
    formularioTarjeta.reset();
    modalTarjeta.show();
  });

  formularioTarjeta.addEventListener('submit', function (event) {
    event.preventDefault();
    const tarjeta = document.createElement('div');
    tarjeta.className = 'wallet-card list-group-item d-flex align-items-center gap-3 py-3';

    const icono = document.createElement('span');
    icono.className = 'wallet-card__icon rounded';
    icono.setAttribute('aria-hidden', 'true');
    icono.textContent = '🚌';

    const informacion = document.createElement('div');
    informacion.className = 'min-w-0 flex-grow-1';

    const nombre = document.createElement('h2');
    nombre.className = 'h6 mb-1';
    nombre.textContent = document.getElementById('inputNombreTarjeta').value.trim();

    const descripcion = document.createElement('p');
    descripcion.className = 'text-secondary small mb-0';
    descripcion.textContent = document.getElementById('inputDetalleTarjeta').value.trim();

    informacion.append(nombre, descripcion);
    tarjeta.append(icono, informacion);
    listaTarjetas.append(tarjeta);
    modalTarjeta.hide();
  });
}

function activarAutenticacion() {
  const formularioInicio = document.getElementById('formIniciarSesion');
  const formularioRegistro = document.getElementById('formRegistro');
  if (!formularioInicio || !formularioRegistro) return;

  const botonInicio = document.getElementById('tabIniciarSesion');
  const botonRegistro = document.getElementById('tabRegistro');
  const aviso = document.getElementById('authNotice');
  const contrasena = document.getElementById('contrasenaRegistro');
  const confirmarContrasena = document.getElementById('confirmarContrasena');

  function mostrarFormulario(registroActivo) {
    formularioInicio.hidden = registroActivo;
    formularioRegistro.hidden = !registroActivo;
    botonInicio.setAttribute('aria-pressed', String(!registroActivo));
    botonRegistro.setAttribute('aria-pressed', String(registroActivo));
    aviso.hidden = true;
  }

  function validarContrasenas() {
    confirmarContrasena.setCustomValidity(
      confirmarContrasena.value === contrasena.value ? '' : 'Las contraseñas no coinciden.'
    );
  }

  botonInicio.addEventListener('click', function () {
    mostrarFormulario(false);
  });
  botonRegistro.addEventListener('click', function () {
    mostrarFormulario(true);
  });
  contrasena.addEventListener('input', validarContrasenas);
  confirmarContrasena.addEventListener('input', validarContrasenas);

  [formularioInicio, formularioRegistro].forEach(function (formulario) {
    formulario.addEventListener('submit', function (event) {
      event.preventDefault();
      aviso.textContent = 'El backend de autenticación aún no está conectado. No se ha enviado ni guardado ningún dato.';
      aviso.hidden = false;
    });
  });
}