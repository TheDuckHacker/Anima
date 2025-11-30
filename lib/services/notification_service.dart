import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:miapp/models/notification_message.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    try {
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      final initialized = await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      if (initialized != true) {
        debugPrint('Notificaciones locales: inicialización fallida');
        return;
      }

      // Crear canal de notificaciones para Android
      const androidChannel = AndroidNotificationChannel(
        'emotional_wellbeing_channel',
        'Anima',
        description: 'Notificaciones de apoyo emocional',
        importance: Importance.high,
      );

      final androidImplementation = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      if (androidImplementation != null) {
        await androidImplementation.createNotificationChannel(androidChannel);

        // Solicitar permisos en Android 13+
        await androidImplementation.requestNotificationsPermission();
      }
    } catch (e) {
      debugPrint('Error al inicializar notificaciones: $e');
      // No lanzar el error para que la app pueda continuar funcionando
    }
  }

  static void _onNotificationTapped(NotificationResponse response) {
    // Manejar cuando se toca una notificación
    // Puedes navegar a una pantalla específica aquí
  }

  static Future<void> showNotification(NotificationMessage notification) async {
    const androidDetails = AndroidNotificationDetails(
      'emotional_wellbeing_channel',
      'Bienestar Emocional',
      channelDescription: 'Notificaciones de apoyo emocional',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      notification.id.hashCode,
      notification.title,
      notification.message,
      details,
    );
  }

  static Future<void> showSimpleNotification(String title, String body) async {
    const androidDetails = AndroidNotificationDetails(
      'emotional_wellbeing_channel',
      'Bienestar Emocional',
      channelDescription: 'Notificaciones de apoyo emocional',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch % 100000,
      title,
      body,
      details,
    );
  }

  static Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }
}
