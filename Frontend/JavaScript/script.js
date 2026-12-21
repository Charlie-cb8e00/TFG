function irA(event, url) {
  window.location.href = url;
}

document.addEventListener('DOMContentLoaded', function () {
  activarAlarmas();
  activarMonedero();
  activarAutenticacion();
});

const API_MONEDEROS_URL = 'http://localhost:8080/api/monederos';
const USUARIO_ID_MONEDERO = 4;

function iconoPorTipoTarjeta(tipo) {
  if (tipo === 'estudiante') return '🎫';
  if (tipo === 'bancaria' || tipo === 'credito') return '💳';
  return '🚌';
}

function crearElementoTarjeta(item) {
  const tarjeta = document.createElement('div');
  tarjeta.className = 'wallet-card list-group-item d-flex align-items-center gap-3 py-3';

  const icono = document.createElement('span');
  icono.className = 'wallet-card__icon rounded';
  icono.setAttribute('aria-hidden', 'true');
  icono.textContent = iconoPorTipoTarjeta(item.tipoTarjeta);

  const informacion = document.createElement('div');
  informacion.className = 'min-w-0 flex-grow-1';

  const nombre = document.createElement('h2');
  nombre.className = 'h6 mb-1';
  nombre.textContent = item.nombre;

  const saldoNum = Number(item.saldo ?? 0).toFixed(2);
  const descripcion = document.createElement('p');
  descripcion.className = 'text-secondary small mb-0';
  descripcion.textContent = `${item.tipoTarjeta} · Saldo: ${saldoNum} €`;

  informacion.append(nombre, descripcion);
  tarjeta.append(icono, informacion);
  return tarjeta;
}

function activarMonedero() {
  const formularioTarjeta = document.getElementById('formTarjeta');
  const listaTarjetas = document.querySelector('.list-group');
  if (!formularioTarjeta || !listaTarjetas) return;

  const modalTarjeta = bootstrap.Modal.getOrCreateInstance(
    document.getElementById('modalNuevaTarjeta')
  );

  async function cargarTarjetas() {
    try {
      const resp = await fetch(`${API_MONEDEROS_URL}/usuario/${USUARIO_ID_MONEDERO}`);
      if (!resp.ok) {
        throw new Error('Error al cargar monederos: ' + resp.status);
      }
      const tarjetas = await resp.json();
      if (!Array.isArray(tarjetas)) return;

      const fragment = document.createDocumentFragment();
      tarjetas.forEach(item => fragment.append(crearElementoTarjeta(item)));
      listaTarjetas.replaceChildren(fragment);
    } catch (error) {
      console.warn('No se pudieron cargar las tarjetas desde el backend:', error);
    }
  }

  cargarTarjetas();

  document.getElementById('btnNuevaTarjeta').addEventListener('click', function () {
    formularioTarjeta.reset();
    modalTarjeta.show();
  });

  formularioTarjeta.addEventListener('submit', async function (event) {
    event.preventDefault();

    const nombre = document.getElementById('inputNombreTarjeta').value.trim();
    const tipoSelect = document.getElementById('inputTipoTarjeta');
    const saldoInput = document.getElementById('inputSaldoTarjeta');

    const payload = {
      nombre,
      tipoTarjeta: tipoSelect ? tipoSelect.value : 'transporte',
      saldo: saldoInput ? Number(saldoInput.value) : 0,
      usuarioId: USUARIO_ID_MONEDERO
    };

    try {
      const resp = await fetch(API_MONEDEROS_URL, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload)
      });

      if (!resp.ok) {
        throw new Error('Error al guardar la tarjeta: ' + resp.status);
      }

      const guardada = await resp.json();
      listaTarjetas.append(crearElementoTarjeta(guardada));
      modalTarjeta.hide();
    } catch (error) {
      console.error(error);
      alert('No se pudo guardar la tarjeta en el backend.');
    }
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

const API_AUTH_URL = 'http://localhost:8080/api/auth';
const STORAGE_USUARIO_KEY = 'geobus_usuario';

function obtenerUsuarioActual() {
  try {
    const raw = sessionStorage.getItem(STORAGE_USUARIO_KEY);
    return raw ? JSON.parse(raw) : null;
  } catch (error) {
    return null;
  }
}

function obtenerUsuarioIdActivo(fallbackId = 1) {
  const usuario = obtenerUsuarioActual();
  return usuario && usuario.id != null ? Number(usuario.id) : fallbackId;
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
  const enlaceAuth = document.querySelector('.topbar__auth');

  const usuarioActual = obtenerUsuarioActual();
  if (enlaceAuth && usuarioActual && usuarioActual.nombre) {
    enlaceAuth.textContent = usuarioActual.nombre;
  }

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

  formularioInicio.addEventListener('submit', async function (event) {
    event.preventDefault();
    const correo = document.getElementById('correoInicio').value.trim();
    const password = document.getElementById('contrasenaInicio').value;

    try {
      const resp = await fetch(`${API_AUTH_URL}/login`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ correo, contrasena: password })
      });

      if (!resp.ok) {
        const msg = await resp.text();
        aviso.textContent = msg || 'No se pudo iniciar sesión.';
        aviso.hidden = false;
        return;
      }

      const usuario = await resp.json();
      sessionStorage.setItem(STORAGE_USUARIO_KEY, JSON.stringify(usuario));
      window.location.href = 'index.html';
    } catch (error) {
      console.error(error);
      aviso.textContent = 'No se pudo conectar con el backend de autenticación.';
      aviso.hidden = false;
    }
  });

  formularioRegistro.addEventListener('submit', async function (event) {
    event.preventDefault();
    const nombre = document.getElementById('nombreRegistro').value.trim();
    const correo = document.getElementById('correoRegistro').value.trim();
    const password = contrasena.value;

    try {
      const resp = await fetch(`${API_AUTH_URL}/registro`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ nombre, correo, contrasena: password })
      });

      if (!resp.ok) {
        const msg = await resp.text();
        aviso.textContent = msg || 'No se pudo completar el registro.';
        aviso.hidden = false;
        return;
      }

      const usuario = await resp.json();
      sessionStorage.setItem(STORAGE_USUARIO_KEY, JSON.stringify(usuario));
      window.location.href = 'index.html';
    } catch (error) {
      console.error(error);
      aviso.textContent = 'No se pudo conectar con el backend de registro.';
      aviso.hidden = false;
    }
  });
}

const API_AVISOS_URL = 'http://localhost:8080/api/avisos';
const USUARIO_ID_AVISOS = 4;

function crearElementoAlarma(aviso) {
  const alarma = document.createElement('div');
  alarma.className = 'alarm';
  alarma.dataset.id = String(aviso.id);
  alarma.dataset.tiempo = String(aviso.tiempo);
  alarma.dataset.paradaId = String(aviso.paradaId);

  const tiempo = document.createElement('span');
  tiempo.className = 'alarm__time';
  tiempo.textContent = `${aviso.tiempo}m`;

  const info = document.createElement('span');
  info.className = 'alarm__info';

  const nombre = document.createElement('strong');
  nombre.className = 'alarm__name';
  nombre.textContent = aviso.nombre;

  const parada = document.createElement('strong');
  parada.className = 'alarm__stop';
  parada.textContent = aviso.nombreParada || `Parada ${aviso.paradaId}`;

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
  alarma.append(tiempo, info);
  return alarma;
}

function activarAlarmas() {
  const contenidoAlarmas = document.querySelector('.content[aria-label="Alarmas configuradas"]');
  const modalEditarElement = document.getElementById('modalEditar');
  const formularioAlarma = document.getElementById('formAlarma');
  if (!contenidoAlarmas || !modalEditarElement || !formularioAlarma) return;

  const modalEditar = bootstrap.Modal.getOrCreateInstance(modalEditarElement);
  const modalEliminarElement = document.getElementById('modalEliminar');
  const modalEliminar = bootstrap.Modal.getOrCreateInstance(modalEliminarElement);
  let alarmaActual = null;

  async function cargarAlarmas() {
    try {
      const resp = await fetch(`${API_AVISOS_URL}/usuario/${USUARIO_ID_AVISOS}`);
      if (!resp.ok) throw new Error('Error al cargar alarmas: ' + resp.status);
      const avisos = await resp.json();
      if (!Array.isArray(avisos)) return;

      const fragment = document.createDocumentFragment();
      avisos.forEach(aviso => fragment.append(crearElementoAlarma(aviso)));
      contenidoAlarmas.replaceChildren(fragment);
    } catch (error) {
      console.warn('No se pudieron cargar las alarmas desde el backend:', error);
    }
  }

  cargarAlarmas();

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
      document.getElementById('inputTiempoAlarma').value = alarmaActual.dataset.tiempo || '';
      document.getElementById('inputNombreAlarma').value =
        alarmaActual.querySelector('.alarm__name').textContent;
      document.getElementById('inputParadaAlarma').value = alarmaActual.dataset.paradaId || '';
      document.getElementById('modalEditarLabel').textContent = 'Editar alarma';
      document.getElementById('btnConfirmarEditar').textContent = 'Confirmar';
      modalEditar.show();
    } else {
      modalEliminar.show();
    }
  });

  formularioAlarma.addEventListener('submit', async function (event) {
    event.preventDefault();

    const tiempo = Number(document.getElementById('inputTiempoAlarma').value);
    const nombre = document.getElementById('inputNombreAlarma').value.trim();
    const paradaId = Number(document.getElementById('inputParadaAlarma').value);

    const payload = {
      nombre,
      tiempo,
      usuarioId: USUARIO_ID_AVISOS,
      paradaId
    };

    try {
      const esEdicion = Boolean(alarmaActual && alarmaActual.dataset.id);
      const url = esEdicion
        ? `${API_AVISOS_URL}/${alarmaActual.dataset.id}`
        : API_AVISOS_URL;
      const method = esEdicion ? 'PUT' : 'POST';

      const resp = await fetch(url, {
        method,
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload)
      });

      if (!resp.ok) throw new Error('Error al guardar alarma: ' + resp.status);

      const guardado = await resp.json();
      const nuevoElemento = crearElementoAlarma(guardado);

      if (esEdicion) {
        alarmaActual.replaceWith(nuevoElemento);
      } else {
        contenidoAlarmas.append(nuevoElemento);
      }

      modalEditar.hide();
    } catch (error) {
      console.error(error);
      alert('No se pudo guardar la alarma en el backend.');
    }
  });

  document.getElementById('btnConfirmarEliminar').addEventListener('click', async function () {
    if (!alarmaActual) return;

    const id = alarmaActual.dataset.id;
    try {
      if (id) {
        const resp = await fetch(`${API_AVISOS_URL}/${id}`, { method: 'DELETE' });
        if (!resp.ok) throw new Error('Error al eliminar alarma: ' + resp.status);
      }
      alarmaActual.remove();
      alarmaActual = null;
      modalEliminar.hide();
    } catch (error) {
      console.error(error);
      alert('No se pudo eliminar la alarma en el backend.');
    }
  });
}