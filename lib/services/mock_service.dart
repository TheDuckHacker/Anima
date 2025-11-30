import 'package:miapp/models/emotion_state.dart';
import 'package:miapp/models/metric.dart';
import 'package:miapp/models/calendar_entry.dart';
import 'package:miapp/models/notification_message.dart';

class MockService {
  // Simular análisis de imagen
  static Future<Map<String, dynamic>> simulateImageAnalysis() async {
    await Future.delayed(const Duration(seconds: 1)); // Simular delay de red

    final emotions = ['happy', 'calm', 'neutral', 'sad', 'stressed'];
    final states = ['stable', 'anxious', 'sad', 'nervous'];
    final selectedEmotion =
        emotions[DateTime.now().millisecond % emotions.length];
    final selectedState = states[DateTime.now().millisecond % states.length];

    return {
      'emotion': selectedEmotion,
      'overall_state': selectedState,
      'posture': {
        'head_down': selectedState == 'sad',
        'shoulders_shrugged': selectedState == 'anxious',
        'hands_on_face': selectedState == 'nervous',
      },
      'scores': {
        'happy': selectedEmotion == 'happy' ? 0.85 : 0.2,
        'sad': selectedEmotion == 'sad' ? 0.75 : 0.15,
        'stressed': selectedEmotion == 'stressed' ? 0.80 : 0.25,
        'calm': selectedEmotion == 'calm' ? 0.90 : 0.30,
        'neutral': selectedEmotion == 'neutral' ? 0.70 : 0.20,
      },
      'session_id': DateTime.now().millisecondsSinceEpoch,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  // Simular sesiones del día
  static List<Map<String, dynamic>> generateMockSessions() {
    final now = DateTime.now();
    final sessions = <Map<String, dynamic>>[];

    // Generar sesiones para las últimas 6 horas
    for (int i = 0; i < 6; i++) {
      final hour = now.hour - i;
      if (hour < 0) break;

      final sessionTime = DateTime(now.year, now.month, now.day, hour);
      final states = ['stable', 'anxious', 'sad', 'nervous', 'stable'];
      final state = states[i % states.length];

      sessions.add({
        'id': 1000 + i,
        'started_at': sessionTime.toIso8601String(),
        'overall_state': state,
        'person_id': 1,
        'duration': 300 + (i * 60),
        'created_at': sessionTime.toIso8601String(),
      });
    }

    return sessions.reversed.toList(); // Más antiguas primero
  }

  // Simular métricas del día
  static List<Metric> generateMockMetrics() {
    final now = DateTime.now();
    final metrics = <Metric>[];

    // Generar métricas por hora para las últimas 6 horas
    for (int i = 0; i < 6; i++) {
      final hour = now.hour - i;
      if (hour < 0) break;

      final metricDate = DateTime(now.year, now.month, now.day, hour);

      // Variar los valores para hacerlos más realistas
      final baseStress = 0.3 + (i * 0.1);
      final baseMood = 0.7 - (i * 0.05);
      final baseEnergy = 0.6 + (i * 0.03);
      final baseFatigue = 0.4 - (i * 0.02);

      metrics.add(
        Metric(
          id: 'mock_metric_$hour',
          date: metricDate,
          stress: baseStress.clamp(0.0, 1.0),
          mood: baseMood.clamp(0.0, 1.0),
          energy: baseEnergy.clamp(0.0, 1.0),
          fatigue: baseFatigue.clamp(0.0, 1.0),
        ),
      );
    }

    return metrics.reversed.toList(); // Más antiguas primero
  }

  // Simular estado emocional actual
  static EmotionState? generateMockEmotionState() {
    final states = [
      EmotionType.happy,
      EmotionType.calm,
      EmotionType.neutral,
      EmotionType.sad,
      EmotionType.stressed,
    ];

    final selectedType = states[DateTime.now().minute % states.length];

    return EmotionState(
      id: 'mock_emotion_${DateTime.now().millisecondsSinceEpoch}',
      type: selectedType,
      intensity: 0.6 + (DateTime.now().second % 40) / 100,
      timestamp: DateTime.now(),
      recommendation: _getRecommendation(selectedType),
      metadata: {'source': 'mock', 'simulated': true},
    );
  }

  static String _getRecommendation(EmotionType type) {
    switch (type) {
      case EmotionType.happy:
        return '¡Excelente! Mantén este estado positivo.';
      case EmotionType.calm:
        return 'Estás en un estado de equilibrio. Perfecto para mantener la calma.';
      case EmotionType.neutral:
        return 'Estado neutral. Es un buen momento para reflexionar.';
      case EmotionType.sad:
        return 'Es válido sentirse así. Considera hablar con alguien de confianza.';
      case EmotionType.stressed:
        return 'Tómate un momento para respirar y relajarte.';
    }
  }

  // Simular datos de calendario
  static List<CalendarEntry> generateMockCalendarEntries() {
    final now = DateTime.now();
    final entries = <CalendarEntry>[];

    // Generar entradas para los últimos 7 días
    for (int i = 0; i < 7; i++) {
      final date = now.subtract(Duration(days: i));
      final emotionTypes = [
        EmotionType.happy,
        EmotionType.calm,
        EmotionType.neutral,
        EmotionType.sad,
        EmotionType.stressed,
      ];

      entries.add(
        CalendarEntry(
          date: DateTime(date.year, date.month, date.day),
          emotionType: emotionTypes[i % emotionTypes.length],
          averageStress: 0.3 + (i * 0.05),
          averageMood: 0.7 - (i * 0.03),
          note: '${3 + i} sesión(es) registrada(s)',
        ),
      );
    }

    return entries.reversed.toList();
  }

  // Simular notificaciones
  static List<NotificationMessage> generateMockNotifications() {
    final now = DateTime.now();
    return [
      NotificationMessage(
        id: '1',
        title: 'Recordatorio',
        message: 'Es hora de realizar tu análisis diario',
        type: NotificationType.reminder,
        timestamp: now.subtract(const Duration(hours: 2)),
        isRead: false,
      ),
      NotificationMessage(
        id: '2',
        title: 'Alerta de Ansiedad',
        message: 'Se detectó un nivel elevado de ansiedad',
        type: NotificationType.alert,
        timestamp: now.subtract(const Duration(days: 1)),
        isRead: true,
      ),
      NotificationMessage(
        id: '3',
        title: 'Soporte',
        message: 'Recuerda que puedes contactar a tu terapeuta',
        type: NotificationType.support,
        timestamp: now.subtract(const Duration(days: 2)),
        isRead: false,
      ),
    ];
  }
}
