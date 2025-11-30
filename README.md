# 📱 Anima

Aplicación Flutter para gestión de bienestar emocional que consume datos de un backend Python con IA que analiza expresiones faciales, movimientos físicos y señales de estrés.

## 🏗️ Arquitectura

La aplicación sigue una arquitectura limpia (Clean Architecture) con las siguientes capas:

```
lib/
├── core/              # Configuración y constantes
│   ├── constants/     # Colores, strings, API
│   ├── theme/         # Tema global
│   └── utils/         # Utilidades
├── models/            # Modelos de datos
├── services/          # Servicios (API, Storage, Notifications)
├── providers/         # State management con Riverpod
├── screens/           # Pantallas de la aplicación
├── widgets/           # Widgets reutilizables
└── main.dart          # Punto de entrada
```

## 📦 Dependencias Principales

- **flutter_riverpod**: State management
- **http**: Cliente HTTP para API
- **shared_preferences**: Almacenamiento local
- **flutter_local_notifications**: Notificaciones locales
- **fl_chart**: Gráficas y visualización de datos
- **table_calendar**: Calendario interactivo
- **intl**: Formateo de fechas

## 🚀 Configuración

### 1. Instalar dependencias

```bash
flutter pub get
```

### 2. Configurar URL del backend

Edita `lib/core/constants/api_constants.dart` y cambia la URL base:

```dart
static const String baseUrl = 'https://tu-backend-url.com/api';
```

### 3. Configurar notificaciones (Android)

Para Android, asegúrate de tener los permisos en `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```

## 📱 Pantallas

1. **Splash Screen**: Pantalla de inicio con animación
2. **Login/Register**: Autenticación con validación
3. **Home**: Estado emocional actual y métricas del día
4. **Métricas Diarias**: Gráficas de evolución (estrés, ánimo, energía, cansancio)
5. **Calendario Emocional**: Vista mensual con estados emocionales
6. **Notificaciones**: Lista de notificaciones de apoyo
7. **Perfil**: Datos del usuario y configuración

## 🔌 API Endpoints

La aplicación espera los siguientes endpoints:

- `POST /api/auth/login` - Iniciar sesión
- `POST /api/auth/register` - Registrarse
- `GET /api/emotion/current` - Estado emocional actual
- `GET /api/metrics/daily` - Métricas diarias
- `GET /api/notifications` - Notificaciones
- `GET /api/calendar` - Datos del calendario

Ver `lib/core/utils/json_examples.dart` para ejemplos de respuestas JSON esperadas.

## 🎨 Diseño

- **Colores**: Tonos azules, morados y turquesa
- **Estilo**: Minimalista y moderno
- **Componentes**: Cards redondeadas, sombras suaves, iconografía clara

## 🔐 Autenticación

- Token JWT almacenado en `shared_preferences`
- Validación automática de sesión al iniciar
- Logout limpia todos los datos locales

## 📊 Modelos de Datos

- **User**: Información del usuario
- **EmotionState**: Estado emocional con tipo, intensidad y recomendación
- **Metric**: Métricas diarias (estrés, ánimo, energía, cansancio)
- **NotificationMessage**: Notificaciones de apoyo
- **CalendarEntry**: Entradas del calendario emocional

## 🔔 Notificaciones

Las notificaciones locales se muestran cuando:
- El backend envía nuevas notificaciones
- Se reciben recomendaciones del sistema
- Hay alertas de bienestar

## 🧪 Próximos Pasos

1. Conectar con el backend real
2. Implementar actualización en tiempo real (WebSockets)
3. Agregar más tipos de gráficas
4. Implementar exportación de datos
5. Agregar modo oscuro
6. Internacionalización (i18n)

## 📝 Notas

- La aplicación está lista para consumir la API del backend
- Los modelos están preparados para parsear los JSON del backend
- El manejo de errores está implementado en todos los servicios
- La navegación está completamente funcional

## 👨‍💻 Desarrollo

Para ejecutar la aplicación:

```bash
flutter run
```

Para generar el APK:

```bash
flutter build apk
```

---

Desarrollado con ❤️ usando Flutter
