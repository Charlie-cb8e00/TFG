function irA(event, url) {
  window.location.href = url;
}

document.addEventListener('DOMContentLoaded', function () {
  actualizarBotonInicioSesion();
  activarAlarmas();
  activarMonedero();
  activarAutenticacion();
});

function actualizarBotonInicioSesion() {
  const botonInicioSesion = document.querySelector('.topbar__auth[href="auth.html"]');
  if (!botonInicioSesion) return;

  const apiBase = window.GEOBUS_API_BASE_URL
    || (window.location.hostname === '127.0.0.1' ? 'http://127.0.0.1:8080' : 'http://localhost:8080');

  fetch(apiBase + '/api/auth/me', { credentials: 'include' })
    .then(function (respuesta) {
      if (respuesta.ok) {
        botonInicioSesion.hidden = true;
      } else if (respuesta.status !== 401) {
        console.error('No se pudo comprobar la sesión:', respuesta.status);
      }
    })
    .catch(function (error) {
      console.error('No se pudo comprobar la sesión:', error);
    });
}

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
  const pestanas = document.querySelector('.auth-tabs');
  const aviso = document.getElementById('authNotice');
  const botonCerrarSesion = document.getElementById('botonCerrarSesion');
  const contrasena = document.getElementById('contrasenaRegistro');
  const confirmarContrasena = document.getElementById('confirmarContrasena');
<<<<<<< Updated upstream
  const apiBase = window.GEOBUS_API_BASE_URL
    || (window.location.hostname === '127.0.0.1' ? 'http://127.0.0.1:8080' : 'http://localhost:8080');

  function mostrarAviso(mensaje) {
    aviso.textContent = mensaje;
    aviso.hidden = false;
  }

  async function solicitarApi(ruta, opciones) {
    const respuesta = await fetch(apiBase + ruta, {
      ...opciones,
      credentials: 'include',
      headers: {
        'Content-Type': 'application/json',
        ...(opciones && opciones.headers)
      }
    });
    const datos = respuesta.status === 204 ? null : await respuesta.json().catch(function () { return null; });
    if (!respuesta.ok) {
      const mensaje = datos && (datos.message || datos.detail);
      const error = new Error(mensaje || 'No se pudo completar la solicitud.');
      error.status = respuesta.status;
      throw error;
    }
    return datos;
  }

  function mostrarSesion(usuario) {
    mostrarAviso('Sesión iniciada como ' + usuario.nombre + ' (' + usuario.correo + ').');
    botonCerrarSesion.hidden = false;
    formularioInicio.hidden = true;
    formularioRegistro.hidden = true;
    pestanas.hidden = true;
    botonInicio.setAttribute('aria-pressed', 'false');
    botonRegistro.setAttribute('aria-pressed', 'false');
  }
=======
  const apiAuth = 'http://localhost:8080/api/auth';
>>>>>>> Stashed changes

  function mostrarFormulario(registroActivo) {
    formularioInicio.hidden = registroActivo;
    formularioRegistro.hidden = !registroActivo;
    pestanas.hidden = false;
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

  formularioInicio.addEventListener('submit', async function (event) {
    event.preventDefault();
<<<<<<< Updated upstream
    const boton = formularioInicio.querySelector('[type="submit"]');
    boton.disabled = true;
    try {
      const usuario = await solicitarApi('/api/auth/login', {
        method: 'POST',
        body: JSON.stringify({
          correo: document.getElementById('correoInicio').value,
          contrasena: document.getElementById('contrasenaInicio').value
        })
      });
      mostrarSesion(usuario);
    } catch (error) {
      mostrarAviso(error.message || 'No se pudo conectar con el servidor.');
    } finally {
      boton.disabled = false;
    }
=======
    await enviarAutenticacion(formularioInicio, `${apiAuth}/login`, 'login', aviso);
>>>>>>> Stashed changes
  });

  formularioRegistro.addEventListener('submit', async function (event) {
    event.preventDefault();
<<<<<<< Updated upstream
    validarContrasenas();
    if (!formularioRegistro.reportValidity()) return;

    const boton = formularioRegistro.querySelector('[type="submit"]');
    boton.disabled = true;
    try {
      const usuario = await solicitarApi('/api/auth/register', {
        method: 'POST',
        body: JSON.stringify({
          nombre: document.getElementById('nombreRegistro').value,
          correo: document.getElementById('correoRegistro').value,
          contrasena: contrasena.value
        })
      });
      mostrarSesion(usuario);
    } catch (error) {
      mostrarAviso(error.message || 'No se pudo conectar con el servidor.');
    } finally {
      boton.disabled = false;
    }
  });

  botonCerrarSesion.addEventListener('click', async function () {
    botonCerrarSesion.disabled = true;
    try {
      await solicitarApi('/api/auth/logout', { method: 'POST' });
      botonCerrarSesion.hidden = true;
      mostrarFormulario(false);
      formularioInicio.reset();
      formularioRegistro.reset();
      mostrarAviso('Has cerrado sesión.');
    } catch (error) {
      mostrarAviso(error.message || 'No se pudo cerrar la sesión.');
    } finally {
      botonCerrarSesion.disabled = false;
    }
  });

  solicitarApi('/api/auth/me', { method: 'GET' })
    .then(mostrarSesion)
    .catch(function (error) {
      botonCerrarSesion.hidden = true;
      if (error.status !== 401) {
        mostrarAviso('No se pudo conectar con el backend. Comprueba que está iniciado y vuelve a intentarlo.');
      }
    });
=======
    await enviarAutenticacion(formularioRegistro, `${apiAuth}/registro`, 'registro', aviso);
  });
}

async function enviarAutenticacion(formulario, url, tipo, aviso) {
  const boton = formulario.querySelector('button[type="submit"]');
  boton.disabled = true;
  aviso.hidden = false;
  aviso.textContent = tipo === 'login' ? 'Iniciando sesión...' : 'Creando cuenta...';

  const datos = Object.fromEntries(new FormData(formulario).entries());
  try {
    const respuesta = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(datos)
    });

    if (!respuesta.ok) {
      if (respuesta.status === 401) {
        aviso.textContent = 'Correo o contraseña incorrectos.';
      } else if (respuesta.status === 409) {
        aviso.textContent = 'Ya existe una cuenta con ese correo.';
      } else if (respuesta.status === 400) {
        aviso.textContent = 'Revisa los datos introducidos e inténtalo de nuevo.';
      } else {
        aviso.textContent = 'No se pudo completar la operación. Inténtalo de nuevo más tarde.';
      }
      return;
    }

    const usuario = await respuesta.json();
    if (tipo === 'registro') {
      formulario.reset();
      document.getElementById('correoInicio').value = usuario.correo;
      document.getElementById('tabIniciarSesion').click();
      aviso.textContent = `Cuenta creada para ${usuario.nombre}. Ya puedes iniciar sesión.`;
      aviso.hidden = false;
    } else {
      aviso.textContent = `Inicio de sesión correcto. Bienvenido/a, ${usuario.nombre}.`;
    }
  } catch (error) {
    aviso.textContent = 'No se pudo conectar con el servidor. Comprueba que el backend esté en ejecución.';
  } finally {
    boton.disabled = false;
  }
>>>>>>> Stashed changes
}