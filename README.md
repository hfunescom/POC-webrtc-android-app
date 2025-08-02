# WebRTC Mobile App

Este proyecto Flutter muestra una implementaci\u00f3n b\u00e1sica de un cliente WebRTC utilizando [flutter\_webrtc](https://pub.dev/packages/flutter_webrtc). La aplicaci\u00f3n se conecta a un servidor de señalizaci\u00f3n mediante WebSocket, recibe una oferta SDP y responde con la respuesta adecuada. Adem\u00e1s solicita acceso al micr\u00f3fono y la c\u00e1mara para enviar la media local y muestra el video remoto.

## Ejecuci\u00f3n

1. Instala [Flutter](https://flutter.dev) en tu equipo.
2. Descarga las dependencias con:

```bash
flutter pub get
```

3. Ejecuta la aplicaci\u00f3n en un dispositivo o emulador:

```bash
flutter run
```

Edita el archivo `lib/main.dart` para establecer la URL del servidor de señalizaci\u00f3n en la constante `kSignalingServerUrl`.
En ese mismo archivo puedes definir el identificador con el que la aplicación se registra automáticamente usando `kPredefinedId` (por ejemplo, un número de teléfono).
La conexión tambien utiliza un servidor STUN gratuito (`stun.l.google.com:19302`) configurado al crear el `RTCPeerConnection`.
