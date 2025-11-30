// Ejemplos de JSON que el backend Python enviará
// Estos son ejemplos de referencia para entender la estructura esperada

class JsonExamples {
  // Ejemplo de respuesta de login
  static const String loginResponse = '''
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "user_123",
    "email": "usuario@example.com",
    "name": "Juan Pérez",
    "created_at": "2024-01-15T10:30:00Z",
    "preferences": {
      "notifications_enabled": true,
      "preferred_hours": ["09:00", "14:00", "20:00"]
    }
  }
}
''';

  // Ejemplo de respuesta de registro
  static const String registerResponse = '''
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "user_123",
    "email": "usuario@example.com",
    "name": "Juan Pérez",
    "created_at": "2024-01-15T10:30:00Z",
    "preferences": null
  }
}
''';

  // Ejemplo de estado emocional actual
  static const String currentEmotionResponse = '''
{
  "id": "emotion_456",
  "type": "calm",
  "intensity": 0.75,
  "timestamp": "2024-01-15T14:30:00Z",
  "recommendation": "Tomemos agua 1 minuto",
  "metadata": {
    "facial_expression": "neutral",
    "movement_level": "low",
    "stress_indicators": ["slight_tension"]
  }
}
''';

  // Ejemplo de métricas diarias
  static const String dailyMetricsResponse = '''
[
  {
    "id": "metric_789",
    "date": "2024-01-15T00:00:00Z",
    "stress": 0.35,
    "mood": 0.72,
    "energy": 0.68,
    "fatigue": 0.42,
    "additional_data": {
      "analysis_timestamp": "2024-01-15T14:30:00Z",
      "sessions_count": 5
    }
  },
  {
    "id": "metric_788",
    "date": "2024-01-14T00:00:00Z",
    "stress": 0.45,
    "mood": 0.65,
    "energy": 0.60,
    "fatigue": 0.50,
    "additional_data": {
      "analysis_timestamp": "2024-01-14T14:30:00Z",
      "sessions_count": 4
    }
  }
]
''';

  // Ejemplo de notificaciones
  static const String notificationsResponse = '''
[
  {
    "id": "notif_111",
    "title": "Recordatorio de bienestar",
    "message": "Tomemos agua 1 minuto",
    "type": "reminder",
    "timestamp": "2024-01-15T09:00:00Z",
    "is_read": false,
    "action_url": null
  },
  {
    "id": "notif_112",
    "title": "Sugerencia de relajación",
    "message": "Respiremos 5 segundos juntos",
    "type": "suggestion",
    "timestamp": "2024-01-15T14:00:00Z",
    "is_read": false,
    "action_url": null
  },
  {
    "id": "notif_113",
    "title": "Actividad sugerida",
    "message": "¿Qué te parece caminar un rato?",
    "type": "support",
    "timestamp": "2024-01-15T16:00:00Z",
    "is_read": true,
    "action_url": null
  }
]
''';

  // Ejemplo de datos del calendario
  static const String calendarDataResponse = '''
[
  {
    "date": "2024-01-15T00:00:00Z",
    "emotion_type": "calm",
    "average_stress": 0.35,
    "average_mood": 0.72,
    "note": "Día tranquilo, buena energía",
    "tags": ["tranquilo", "productivo"]
  },
  {
    "date": "2024-01-14T00:00:00Z",
    "emotion_type": "stressed",
    "average_stress": 0.65,
    "average_mood": 0.55,
    "note": "Día con más tensión",
    "tags": ["trabajo", "presión"]
  },
  {
    "date": "2024-01-13T00:00:00Z",
    "emotion_type": "happy",
    "average_stress": 0.25,
    "average_mood": 0.85,
    "note": "Excelente día",
    "tags": ["feliz", "relajado"]
  }
]
''';
}

