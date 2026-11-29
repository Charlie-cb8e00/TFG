(function () {
  'use strict';

  const config = window.GEOBUS_PUSH_CONFIG || {};
  let temporizadores = [];
  let registroServiceWorker = null;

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
    if (!config.subscriptionEndpoint) return;

    await fetch(config.apiBaseUrl + config.subscriptionEndpoint, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(suscripcion)
    });
  }

  async function obtenerClavePublica() {
    if (config.vapidPublicKey) return config.vapidPublicKey;
    if (!config.publicKeyEndpoint) return '';

    const respuesta = await fetch(config.apiBaseUrl + config.publicKeyEndpoint);
    if (!respuesta.ok) {
      throw new Error('No se pudo obtener la clave pública VAPID.');
    }
    const datos = await respuesta.json();
    return datos.publicKey || '';
  }

  async function activarNotificaciones() {
    try {
      const permiso = await Notification.requestPermission();
      if (permiso !== 'granted') {
        actualizarBoton();
        return;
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

  document.addEventListener('DOMContentLoaded', async function () {
    actualizarBoton();

    if ('serviceWorker' in navigator) {
      try {
        registroServiceWorker = await navigator.serviceWorker.register('../service-worker.js');
      } catch (error) {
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
        if (!config.testEndpoint) return;

        const respuesta = await fetch(config.apiBaseUrl + config.testEndpoint, {
          method: 'POST'
        });
        if (!respuesta.ok) {
          const datos = await respuesta.json().catch(function () { return {}; });
          window.alert(datos.error || 'No se pudo enviar la notificación de prueba.');
        }
      });
    }
  });

  window.addEventListener('geobus:alarmas-actualizadas', function (event) {
    programarAlarmas(event.detail || []);
  });
})();
