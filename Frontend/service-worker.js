self.addEventListener('push', function (event) {
  let datos = {};

  try {
    datos = event.data ? event.data.json() : {};
  } catch (error) {
    datos = { title: 'GeoBus', body: event.data ? event.data.text() : 'Nueva notificación' };
  }

  const titulo = datos.title || 'GeoBus';
  const opciones = {
    body: datos.body || 'Nueva notificación',
    tag: datos.tag || 'geobus',
    data: datos.data || { url: '/Frontend/HTML/alarms.html' }
  };

  event.waitUntil(self.registration.showNotification(titulo, opciones));
});

self.addEventListener('notificationclick', function (event) {
  event.notification.close();
  const destino = event.notification.data && event.notification.data.url
    ? event.notification.data.url
    : '/Frontend/HTML/alarms.html';

  event.waitUntil(
    clients.matchAll({ type: 'window', includeUncontrolled: true }).then(function (ventanas) {
      for (const ventana of ventanas) {
        if ('focus' in ventana) return ventana.focus();
      }
      return clients.openWindow(destino);
    })
  );
});
