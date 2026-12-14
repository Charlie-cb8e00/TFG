(function () {
  'use strict';

  const config = window.GEOBUS_PUSH_CONFIG || {};
  let temporizadores = [];
  let registroServiceWorker = null;
  let errorRegistroServiceWorker = null;

  function obtenerUrlApi(endpoint) {
    if (!config.apiBaseUrl) {
      throw new Error('Falta configurar la URL del backend en GEOBUS_PUSH_CONFIG.');
    }
    return config.apiBaseUrl.replace(/\/+$/, '') + endpoint;
  }

  async function solicitarApi(endpoint, opciones) {
    const url = obtenerUrlApi(endpoint);
    let respuesta;

    try {
      respuesta = await fetch(url, opciones);
    } catch (error) {
      throw new Error(
        'No se pudo conectar con el backend en ' + url +
        '. Comprueba que Spring Boot está arrancado en el puerto 8080, ' +
        'que la URL es accesible desde este dispositivo y que el backend permite CORS ' +
        'desde el origen de la web. Si usas otro dispositivo, localhost debe ser la IP del ordenador servidor.'
      );
    }

    if (!respuesta.ok) {
      const detalle = await respuesta.text();
      throw new Error(
        'El backend respondió con HTTP ' + respuesta.status +
        (detalle ? ': ' + detalle : '.')
      );
    }

    return respuesta;
  }

  function convertirClaveVapid(claveBase64) {
    const padding = '='.repeat((4 - (claveBase64.length % 4)) % 4);
    const base64 = (claveBase64 + padding).replace(/-/g, '+').replace(/_/g, '/');
    const datos = window.atob(base64);
    const bytes = new Uint8Array(datos.length);
    for (let i = 0; i < datos.length; i += 1) {
      bytes[i] = datos.charCodeAt(i);
    }
    return bytes;
  }

  function actualizarBoton() {
    const boton = document.getElementById('btnActivarNotificaciones');
    if (!boton) return;

    if (!('Notification' in window) || !('serviceWorker' in navigator)) {
      boton.textContent = 'Avisos no compatibles';
      boton.disabled = true;
      return;
    }

    if (Notification.permission === 'granted') {
      boton.textContent = 'Avisos activados';
      boton.classList.remove('btn-outline-danger');
      boton.classList.add('btn-outline-success');
    } else if (Notification.permission === 'denied') {
      boton.textContent = 'Avisos bloqueados';
      boton.disabled = true;
    } else {
      boton.textContent = 'Activar avisos';
    }
  }

  async function enviarSuscripcion(suscripcion) {
    if (!config.subscriptionEndpoint) {
      throw new Error('Falta configurar el endpoint para guardar la suscripción push.');
    }

    await solicitarApi(config.subscriptionEndpoint, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(suscripcion)
    });
  }

  async function obtenerClavePublica() {
    if (config.vapidPublicKey) return config.vapidPublicKey;
    if (!config.publicKeyEndpoint) {
      throw new Error('Falta configurar el endpoint para obtener la clave pública VAPID.');
    }

    const respuesta = await solicitarApi(config.publicKeyEndpoint);
    let datos;
    try {
      datos = await respuesta.json();
    } catch (error) {
      throw new Error('El backend no devolvió una respuesta JSON válida para la clave VAPID.');
    }
    return datos.publicKey || '';
  }

  async function activarNotificaciones() {
    try {
      if (!window.isSecureContext) {
        throw new Error('Las notificaciones requieren HTTPS o abrir la web desde localhost; no uses file://.');
      }

      const permiso = await Notification.requestPermission();
      if (permiso !== 'granted') {
        actualizarBoton();
        return;
      }

      if (errorRegistroServiceWorker) {
        throw new Error('No se pudo registrar el service worker: ' + errorRegistroServiceWorker.message);
      }
      if (!registroServiceWorker) {
        throw new Error('No hay un service worker registrado. Sirve la web desde localhost o HTTPS.');
      }

      registroServiceWorker = await navigator.serviceWorker.ready;

      const clavePublica = await obtenerClavePublica();
      if (!clavePublica) {
        throw new Error('El servidor no tiene configurada una clave pública VAPID.');
      }

      let suscripcion = await registroServiceWorker.pushManager.getSubscription();
      if (!suscripcion) {
        suscripcion = await registroServiceWorker.pushManager.subscribe({
          userVisibleOnly: true,
          applicationServerKey: convertirClaveVapid(clavePublica)
        });
      }
      await enviarSuscripcion(suscripcion);
      actualizarBoton();
    } catch (error) {
      console.error(error);
      window.alert(error.message || 'No se pudieron activar las notificaciones.');
    }
  }

  async function mostrarNotificacion(alarma) {
    const opciones = {
      body: alarma.stop ? 'Tu autobús estará llegando a ' + alarma.stop : 'Es hora de revisar tu autobús.',
      tag: 'geobus-' + alarma.name,
      renotify: true,
      data: { url: '../HTML/alarms.html' }
    };

    if (registroServiceWorker) {
      await registroServiceWorker.showNotification(alarma.name, opciones);
    } else if (Notification.permission === 'granted') {
      new Notification(alarma.name, opciones);
    }
  }

  function calcularTiempoSiguiente(hora) {
    const coincidencia = /^([01]\d|2[0-3]):([0-5]\d)$/.exec(hora);
    if (!coincidencia) return null;

    const siguiente = new Date();
    siguiente.setHours(Number(coincidencia[1]), Number(coincidencia[2]), 0, 0);
    if (siguiente <= new Date()) {
      siguiente.setDate(siguiente.getDate() + 1);
    }
    return siguiente;
  }

  function programarAlarmas(alarmas) {
    temporizadores.forEach(function (temporizador) {
      window.clearTimeout(temporizador);
    });
    temporizadores = [];

    if (Notification.permission !== 'granted') return;

    alarmas.forEach(function (alarma) {
      const siguiente = calcularTiempoSiguiente(alarma.time);
      if (!siguiente) return;

      const retraso = siguiente.getTime() - Date.now();
      const temporizador = window.setTimeout(function () {
        mostrarNotificacion(alarma);
        programarAlarmas(alarmas);
      }, Math.min(retraso, 2147483647));
      temporizadores.push(temporizador);
    });
  }

  window.geobusPush = {
    programarAlarmas: programarAlarmas
  };

  window.addEventListener('geobus:sesion-validada', async function () {
    actualizarBoton();

    if ('serviceWorker' in navigator) {
      try {
        registroServiceWorker = await navigator.serviceWorker.register('../service-worker.js');
      } catch (error) {
        errorRegistroServiceWorker = error;
        console.error('No se pudo registrar el service worker:', error);
      }
    }

    const boton = document.getElementById('btnActivarNotificaciones');
    if (boton) {
      boton.addEventListener('click', activarNotificaciones);
    }

    const botonPrueba = document.getElementById('btnProbarNotificacion');
    if (botonPrueba) {
      botonPrueba.addEventListener('click', async function () {
        if (Notification.permission !== 'granted') {
          window.alert('Activa primero las notificaciones.');
          return;
        }
        try {
          if (!config.testEndpoint) {
            throw new Error('Falta configurar el endpoint para enviar una notificación de prueba.');
          }
          await solicitarApi(config.testEndpoint, { method: 'POST' });
        } catch (error) {
          console.error(error);
          window.alert(error.message || 'No se pudo enviar la notificación de prueba.');
        }
      });
    }
  });

  window.addEventListener('geobus:alarmas-actualizadas', function (event) {
    programarAlarmas(event.detail || []);
  });
})();
