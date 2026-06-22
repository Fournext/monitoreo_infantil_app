# Guía de Configuración y Pruebas: Firebase y Notificaciones

Esta guía describe los pasos necesarios para configurar Firebase Cloud Messaging (FCM) en Android, realizar pruebas de envío de notificaciones push, y los pasos futuros recomendados para acoplar esta aplicación a un backend real en producción.

---

## 1. Configuración de Firebase en Android

Para que las notificaciones funcionen de forma real en un dispositivo físico o emulador con Google Play Services, siga estos pasos:

### Paso A: Crear Proyecto en Firebase
1. Vaya a [Firebase Console](https://console.firebase.google.com/).
2. Haga clic en **Agregar proyecto** y nombre el proyecto (ej. `Monitoreo Infantil SIG`).
3. Active o desactive Google Analytics según su preferencia y haga clic en **Crear proyecto**.

### Paso B: Registrar la Aplicación Android
1. En la pantalla principal de su proyecto Firebase, haga clic en el ícono de **Android**.
2. Ingrese el ID de paquete de su aplicación. Puede encontrarlo en `android/app/build.gradle` en la directiva `applicationId` (por defecto suele ser `com.example.monitoreo_infantil_app` o similar).
3. (Opcional) Ingrese el apodo de la app y la firma SHA-1 (necesaria si usará inicio de sesión con Google o enlaces dinámicos).
4. Haga clic en **Registrar app**.

### Paso C: Descargar e Integrar `google-services.json`
1. Descargue el archivo `google-services.json` que le proporciona la consola de Firebase.
2. Copie este archivo en el directorio local:
   `android/app/google-services.json`

### Paso D: Configurar los archivos Gradle en Android
Para que el compilador de Android reconozca las librerías de Firebase, realice los siguientes ajustes en su proyecto Flutter:

1. **Gradle del Proyecto** (`android/build.gradle`):
   Asegúrese de que el classpath del plugin de Google Services esté agregado en el bloque de dependencias:
   ```groovy
   buildscript {
       dependencies {
           // Asegurarse de tener la línea siguiente:
           classpath 'com.google.gms:google-services:4.3.15' // O una versión más reciente
       }
   }
   ```

2. **Gradle de la Aplicación** (`android/app/build.gradle`):
   Agregue el plugin de servicios de Google al final del archivo (o debajo del plugin de Flutter):
   ```groovy
   apply plugin: 'com.android.application'
   // ... otros plugins
   apply plugin: 'com.google.gms.google-services' // <--- AÑADIR ESTA LÍNEA
   ```

---

## 2. Cómo Probar Notificaciones Push con Firebase

Una vez compilada e iniciada la aplicación en un dispositivo físico o emulador:

### Método A: Desde la Consola de Firebase (Prueba Sencilla)
1. En el menú de navegación izquierdo de la consola Firebase, busque la sección **Engage** y haga clic en **Messaging**.
2. Haga clic en **Crear tu primera campaña** y elija **Mensajes de Firebase Notification**.
3. Escriba un título (ej. `Alerta de seguridad`) y un cuerpo de texto.
4. En el panel derecho de vista previa, haga clic en **Enviar mensaje de prueba**.
5. Para esto necesitará el **Token FCM** de su dispositivo. Abra la aplicación de monitoreo, navegue a **Configuración del Dispositivo** y copie el token. Péguelo en el campo de la consola de Firebase y presione el botón de enviar. El celular debería recibir la alerta en tiempo real.

### Método B: Mediante HTTP POST (Simulando el Backend Real)
El backend del SIG enviará peticiones POST directas al servidor de FCM de Google (API v1). Puede simular esta petición usando **Postman** o **cURL**.

**URL de la Petición (FCM v1):**
`POST https://fcm.googleapis.com/v1/projects/SU_PROJECT_ID_AQUÍ/messages:send`

**Cabeceras (Headers):**
* `Content-Type: application/json`
* `Authorization: Bearer <SU_ACCESS_TOKEN_GOOGLE_AUTH>`

**Cuerpo de la Petición (JSON Payload):**
Este es el formato exacto esperado por la aplicación para deserializar la notificación y mapearla como un modelo interno:
```json
{
  "message": {
    "token": "TOKEN_FCM_DEL_DISPOSITIVO_DE_LA_MADRE",
    "notification": {
      "title": "Alerta de seguridad",
      "body": "Mateo salió del área permitida de la guardería."
    },
    "data": {
      "alert_id": "ALT-105",
      "child_code": "NIN-8F42K",
      "child_name": "Mateo",
      "daycare_code": "GUA-SCZ-001",
      "daycare_name": "Guardería Los Pinos",
      "alert_type": "OUT_OF_AREA",
      "severity": "HIGH",
      "status": "NEW",
      "created_at": "2026-06-22T10:30:00"
    }
  }
}
```

---

## 3. Recomendaciones para Conectar con el Backend

Para escalar la aplicación en la siguiente fase e integrarla con un backend HTTP REST con geocercas activas:

1. **Flujo de Autenticación (JWT):**
   * Cuando la madre inicie sesión (`/login`) mediante la API REST (usando `DioClient`), el servidor le devolverá un token JWT.
   * Guarde el JWT en un almacenamiento seguro en el dispositivo.

2. **Registro de Dispositivo (Vincular Token FCM):**
   * Al iniciar sesión exitosamente, llame a un endpoint del backend (ej. `POST /api/v1/devices/register`) enviando el Token FCM obtenido desde `FirebaseMessagingService`.
   * El backend guardará el token y lo asociará al ID de usuario del tutor. De esta forma, el backend sabe exactamente a qué token de dispositivo enviar las alertas push cuando el motor SIG (GIS) detecte que el niño salió de la geocerca.

3. **Arquitectura Limpia Preparada:**
   * La estructura de carpetas implementada separa los repositorios (`NotificationRepository`) por contratos.
   * Actualmente, `NotificationRepositoryImpl` obtiene y guarda notificaciones localmente en SharedPreferences.
   * Para migrar a una conexión real con el backend:
     1. Inyecte `DioClient` en `NotificationRepositoryImpl`.
     2. Modifique `getNotifications()` para realizar una petición HTTP a `GET /api/v1/alerts`.
     3. Siga utilizando SharedPreferences como base de datos local de caché rápida (offline-first) para que la madre pueda abrir su historial de alertas de forma instantánea sin esperar peticiones HTTP lentas.
