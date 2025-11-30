import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:miapp/core/constants/api_constants.dart';
import 'package:miapp/models/user.dart';
import 'package:miapp/models/emotion_state.dart';
import 'package:miapp/models/metric.dart';
import 'package:miapp/models/notification_message.dart';
import 'package:miapp/models/calendar_entry.dart';
import 'package:miapp/models/behavior_report.dart';
import 'package:miapp/services/storage_service.dart';
import 'package:miapp/services/mock_service.dart';

class ApiService {
  final StorageService _storageService = StorageService();
  static const bool useMockData =
      true; // Cambiar a false cuando el servidor esté disponible

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storageService.getAccessToken();
    return {
      'Content-Type': ApiConstants.contentType,
      'ngrok-skip-browser-warning': 'true', // Header necesario para ngrok
      if (token != null)
        ApiConstants.authorization: '${ApiConstants.bearer} $token',
    };
  }

  Future<http.Response> _makeRequest(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final headers = await _getHeaders();
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');

    try {
      http.Response response;
      switch (method.toUpperCase()) {
        case 'GET':
          response = await http
              .get(url, headers: headers)
              .timeout(
                const Duration(milliseconds: ApiConstants.connectTimeout),
              );
          break;
        case 'POST':
          response = await http
              .post(
                url,
                headers: headers,
                body: body != null ? jsonEncode(body) : null,
              )
              .timeout(
                const Duration(milliseconds: ApiConstants.connectTimeout),
              );
          break;
        case 'PUT':
          response = await http
              .put(
                url,
                headers: headers,
                body: body != null ? jsonEncode(body) : null,
              )
              .timeout(
                const Duration(milliseconds: ApiConstants.connectTimeout),
              );
          break;
        case 'PATCH':
          response = await http
              .patch(
                url,
                headers: headers,
                body: body != null ? jsonEncode(body) : null,
              )
              .timeout(
                const Duration(milliseconds: ApiConstants.connectTimeout),
              );
          break;
        default:
          throw Exception('Unsupported HTTP method: $method');
      }

      return response;
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Auth
  Future<Map<String, dynamic>> login(String username, String password) async {
    // El login no requiere autenticación, así que usamos headers sin token
    final headers = {'Content-Type': ApiConstants.contentType};
    final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.login}');

    try {
      final response = await http
          .post(
            url,
            headers: headers,
            body: jsonEncode({'username': username, 'password': password}),
          )
          .timeout(const Duration(milliseconds: ApiConstants.connectTimeout));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final accessToken = data['access'] as String;
        final refreshToken = data['refresh'] as String;
        await _storageService.saveTokens(accessToken, refreshToken);
        if (data['user'] != null) {
          final user = User.fromJson(data['user'] as Map<String, dynamic>);
          await _storageService.saveUserId(user.id.toString());
          if (user.email != null) {
            await _storageService.saveUserEmail(user.email!);
          }
        }
        return data;
      } else {
        // Intentar parsear el error del servidor
        String errorMessage = 'Error al iniciar sesión';
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          if (errorData.containsKey('detail')) {
            errorMessage = errorData['detail'] as String;
          } else if (errorData.containsKey('message')) {
            errorMessage = errorData['message'] as String;
          } else if (errorData.containsKey('non_field_errors')) {
            final errors = errorData['non_field_errors'] as List;
            if (errors.isNotEmpty) {
              errorMessage = errors.first.toString();
            }
          }
        } catch (e) {
          errorMessage = 'Error ${response.statusCode}: ${response.body}';
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Error de red: $e');
    }
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String passwordConfirm,
    required String firstName,
    required String lastName,
  }) async {
    // El registro no requiere autenticación, así que usamos headers sin token
    final headers = {'Content-Type': ApiConstants.contentType};
    final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.register}');

    try {
      final response = await http
          .post(
            url,
            headers: headers,
            body: jsonEncode({
              'username': username,
              'email': email,
              'password': password,
              'password_confirm': passwordConfirm,
              'first_name': firstName,
              'last_name': lastName,
            }),
          )
          .timeout(const Duration(milliseconds: ApiConstants.connectTimeout));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data.containsKey('access') && data.containsKey('refresh')) {
          final accessToken = data['access'] as String;
          final refreshToken = data['refresh'] as String;
          await _storageService.saveTokens(accessToken, refreshToken);
        }
        if (data['user'] != null) {
          final user = User.fromJson(data['user'] as Map<String, dynamic>);
          await _storageService.saveUserId(user.id.toString());
          if (user.email != null) {
            await _storageService.saveUserEmail(user.email!);
          }
        }
        return data;
      } else {
        // Intentar parsear el error del servidor
        String errorMessage = 'Error al registrar usuario';
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          if (errorData.containsKey('detail')) {
            errorMessage = errorData['detail'] as String;
          } else if (errorData.containsKey('message')) {
            errorMessage = errorData['message'] as String;
          } else if (errorData.containsKey('error')) {
            errorMessage = errorData['error'] as String;
          } else if (errorData.containsKey('non_field_errors')) {
            final errors = errorData['non_field_errors'] as List;
            if (errors.isNotEmpty) {
              errorMessage = errors.first.toString();
            }
          } else {
            // Recopilar todos los errores de campos
            final fieldErrors = <String>[];
            errorData.forEach((key, value) {
              if (value is List && value.isNotEmpty) {
                fieldErrors.add('$key: ${value.first}');
              } else if (value is String) {
                fieldErrors.add('$key: $value');
              }
            });
            if (fieldErrors.isNotEmpty) {
              errorMessage = fieldErrors.join(', ');
            }
          }
        } catch (e) {
          errorMessage = 'Error ${response.statusCode}: ${response.body}';
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Error de red: $e');
    }
  }

  Future<Map<String, dynamic>> getAuthProfile() async {
    final response = await _makeRequest('GET', ApiConstants.authProfile);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to get profile: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> updateAuthProfile(
    Map<String, dynamic> profileData,
  ) async {
    final response = await _makeRequest(
      'PATCH',
      ApiConstants.authProfile,
      body: profileData,
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      if (response.body.isEmpty) {
        return {'success': true};
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to update profile: ${response.statusCode}');
    }
  }

  Future<void> logout() async {
    try {
      await _makeRequest('POST', ApiConstants.logout);
    } catch (e) {
      if (kDebugMode) {
        print('Error during logout: $e');
      }
    } finally {
      await _storageService.clearAll();
    }
  }

  Future<Map<String, dynamic>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String newPasswordConfirm,
  }) async {
    final response = await _makeRequest(
      'POST',
      ApiConstants.changePassword,
      body: {
        'old_password': oldPassword,
        'new_password': newPassword,
        'new_password_confirm': newPasswordConfirm,
      },
    );

    if (response.statusCode == 200) {
      return {'success': true};
    } else {
      throw Exception('Failed to change password: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> refreshAccessToken() async {
    final refreshToken = await _storageService.getRefreshToken();
    if (refreshToken == null) {
      throw Exception('No refresh token available');
    }

    final response = await _makeRequest(
      'POST',
      ApiConstants.refreshToken,
      body: {'refresh': refreshToken},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final accessToken = data['access'] as String;
      final newRefreshToken = data['refresh'] as String? ?? refreshToken;
      await _storageService.saveTokens(accessToken, newRefreshToken);
      return data;
    } else {
      throw Exception('Failed to refresh token: ${response.statusCode}');
    }
  }

  // Emotion - Obtener de la última sesión
  Future<EmotionState?> getCurrentEmotion() async {
    // Usar datos simulados si está activado
    if (useMockData) {
      if (kDebugMode) {
        print('😊 Usando datos simulados para emoción actual');
      }
      await Future.delayed(const Duration(milliseconds: 300));
      return MockService.generateMockEmotionState();
    }

    try {
      // Obtener todas las sesiones y tomar la más reciente
      final sessions = await getAllSessions(limit: 1);
      if (sessions.isEmpty) {
        // Si no hay sesiones, usar datos simulados
        return MockService.generateMockEmotionState();
      }

      final latestSession = sessions.first;
      final overallState =
          latestSession['overall_state'] as String? ?? 'stable';

      // Mapear overall_state a EmotionType
      EmotionType emotionType;
      double intensity = 0.7;

      switch (overallState) {
        case 'stable':
          emotionType = EmotionType.calm;
          intensity = 0.6;
          break;
        case 'anxious':
        case 'stressed':
          emotionType = EmotionType.stressed;
          intensity = 0.8;
          break;
        case 'sad':
          emotionType = EmotionType.sad;
          intensity = 0.7;
          break;
        case 'nervous':
          emotionType = EmotionType.stressed;
          intensity = 0.75;
          break;
        default:
          emotionType = EmotionType.neutral;
          intensity = 0.5;
      }

      return EmotionState(
        id: latestSession['id'].toString(),
        type: emotionType,
        intensity: intensity,
        timestamp: latestSession['started_at'] != null
            ? DateTime.parse(latestSession['started_at'])
            : DateTime.now(),
        recommendation: _getRecommendationFromState(overallState),
        metadata: {
          'session_id': latestSession['id'],
          'overall_state': overallState,
        },
      );
    } catch (e) {
      return null;
    }
  }

  String? _getRecommendationFromState(String state) {
    switch (state) {
      case 'anxious':
      case 'stressed':
        return 'Tómate un momento para respirar y relajarte.';
      case 'sad':
        return 'Recuerda que es válido sentirse así. Considera hablar con alguien de confianza.';
      case 'nervous':
        return 'Intenta hacer una pausa y realizar ejercicios de respiración.';
      default:
        return 'Mantén este estado de equilibrio.';
    }
  }

  // Metrics - Mapear desde sesiones del día
  Future<List<Metric>> getDailyMetrics({DateTime? date}) async {
    // Usar datos simulados si está activado
    if (useMockData) {
      if (kDebugMode) {
        print('📊 Usando datos simulados para métricas');
      }
      await Future.delayed(const Duration(milliseconds: 500)); // Simular delay
      return MockService.generateMockMetrics();
    }

    try {
      final targetDate = date ?? DateTime.now();
      final startOfDay = DateTime(
        targetDate.year,
        targetDate.month,
        targetDate.day,
      );
      final endOfDay = startOfDay.add(const Duration(days: 1));

      if (kDebugMode) {
        print('Obteniendo métricas para: ${startOfDay.toString()}');
      }

      // Obtener todas las sesiones
      final sessions = await getAllSessions();

      if (kDebugMode) {
        print('Total de sesiones obtenidas: ${sessions.length}');
      }

      // Filtrar sesiones del día y agrupar por hora
      final daySessions = sessions.where((session) {
        if (session['started_at'] == null) return false;
        try {
          final sessionDate = DateTime.parse(session['started_at']);
          final isInRange =
              sessionDate.isAfter(startOfDay) && sessionDate.isBefore(endOfDay);
          if (kDebugMode && isInRange) {
            print(
              'Sesión del día encontrada: ${session['id']} - ${session['started_at']} - Estado: ${session['overall_state']}',
            );
          }
          return isInRange;
        } catch (e) {
          if (kDebugMode) {
            print(
              'Error parseando fecha de sesión: ${session['started_at']} - $e',
            );
          }
          return false;
        }
      }).toList();

      if (kDebugMode) {
        print('Sesiones del día: ${daySessions.length}');
      }

      if (daySessions.isEmpty) {
        if (kDebugMode) {
          print('No hay sesiones del día, usando datos simulados');
        }
        // Si no hay sesiones reales, usar datos simulados
        return MockService.generateMockMetrics();
      }

      // Agrupar por hora y calcular promedios
      final Map<int, List<Map<String, dynamic>>> sessionsByHour = {};

      for (final session in daySessions) {
        final sessionDate = DateTime.parse(session['started_at']);
        final hour = sessionDate.hour;
        sessionsByHour.putIfAbsent(hour, () => []).add(session);
      }

      // Crear métricas por hora
      final List<Metric> metrics = [];

      for (final entry in sessionsByHour.entries) {
        final hour = entry.key;
        final hourSessions = entry.value;

        // Calcular promedios basados en overall_state
        double totalStress = 0;
        double totalMood = 0;
        double totalEnergy = 0;
        double totalFatigue = 0;

        for (final session in hourSessions) {
          final state = session['overall_state'] as String? ?? 'stable';
          final stressMood = _getStressMoodFromState(state);
          totalStress += stressMood['stress'] as double;
          totalMood += stressMood['mood'] as double;
          totalEnergy += stressMood['energy'] as double;
          totalFatigue += stressMood['fatigue'] as double;
        }

        final count = hourSessions.length;
        final metricDate = DateTime(
          targetDate.year,
          targetDate.month,
          targetDate.day,
          hour,
        );

        metrics.add(
          Metric(
            id: 'metric_${targetDate.day}_$hour',
            date: metricDate,
            stress: totalStress / count,
            mood: totalMood / count,
            energy: totalEnergy / count,
            fatigue: totalFatigue / count,
          ),
        );
      }

      // Ordenar por hora
      metrics.sort((a, b) => a.date.compareTo(b.date));

      if (kDebugMode) {
        print('Métricas generadas: ${metrics.length}');
        for (var metric in metrics) {
          print(
            '  - ${metric.date.hour}:00 - Stress: ${metric.stress.toStringAsFixed(2)}, Mood: ${metric.mood.toStringAsFixed(2)}',
          );
        }
      }

      return metrics;
    } catch (e) {
      if (kDebugMode) {
        print('Error obteniendo métricas, usando datos simulados: $e');
      }
      // Si falla, usar datos simulados
      return MockService.generateMockMetrics();
    }
  }

  Map<String, double> _getStressMoodFromState(String state) {
    switch (state) {
      case 'stable':
        return {'stress': 0.3, 'mood': 0.7, 'energy': 0.7, 'fatigue': 0.3};
      case 'anxious':
      case 'stressed':
        return {'stress': 0.8, 'mood': 0.4, 'energy': 0.5, 'fatigue': 0.6};
      case 'sad':
        return {'stress': 0.5, 'mood': 0.3, 'energy': 0.4, 'fatigue': 0.7};
      case 'nervous':
        return {'stress': 0.7, 'mood': 0.5, 'energy': 0.6, 'fatigue': 0.5};
      default:
        return {'stress': 0.4, 'mood': 0.6, 'energy': 0.6, 'fatigue': 0.4};
    }
  }

  // Notifications - Mapea desde alertas
  Future<List<NotificationMessage>> getNotifications() async {
    // Usar datos simulados si está activado
    if (useMockData) {
      if (kDebugMode) {
        print('🔔 Usando datos simulados para notificaciones');
      }
      await Future.delayed(const Duration(milliseconds: 300));
      return MockService.generateMockNotifications();
    }

    // Mapear alertas a notificaciones
    try {
      final alerts = await getAlerts();
      return alerts.map((alert) {
        return NotificationMessage(
          id: alert['id'].toString(),
          title: alert['alert_type_display'] ?? 'Alerta',
          message: alert['message'] ?? '',
          type: _mapAlertTypeToNotificationType(alert['alert_type']),
          timestamp: DateTime.parse(alert['created_at']),
          isRead: alert['is_reviewed'] ?? false,
        );
      }).toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error obteniendo notificaciones, usando datos simulados: $e');
      }
      return MockService.generateMockNotifications();
    }
  }

  // Calendar - Mapea desde sesiones
  Future<List<CalendarEntry>> getCalendarData({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    // Usar datos simulados si está activado
    if (useMockData) {
      if (kDebugMode) {
        print('📅 Usando datos simulados para calendario');
      }
      await Future.delayed(const Duration(milliseconds: 400));
      return MockService.generateMockCalendarEntries();
    }

    // Mapear sesiones a entradas de calendario
    try {
      final sessions = await getAllSessions();

      // Filtrar por rango de fechas si se proporciona
      List<Map<String, dynamic>> filteredSessions = sessions;
      if (startDate != null && endDate != null) {
        filteredSessions = sessions.where((session) {
          if (session['started_at'] == null) return false;
          final sessionDate = DateTime.parse(session['started_at']);
          return sessionDate.isAfter(
                startDate.subtract(const Duration(days: 1)),
              ) &&
              sessionDate.isBefore(endDate.add(const Duration(days: 1)));
        }).toList();
      }

      // Agrupar sesiones por día
      final Map<String, List<Map<String, dynamic>>> sessionsByDay = {};

      for (final session in filteredSessions) {
        if (session['started_at'] == null) continue;
        final sessionDate = DateTime.parse(session['started_at']);
        final dayKey =
            '${sessionDate.year}-${sessionDate.month}-${sessionDate.day}';
        sessionsByDay.putIfAbsent(dayKey, () => []).add(session);
      }

      // Crear entradas de calendario por día
      final List<CalendarEntry> entries = [];

      for (final entry in sessionsByDay.entries) {
        final daySessions = entry.value;
        if (daySessions.isEmpty) continue;

        // Calcular promedios del día
        double totalStress = 0;
        double totalMood = 0;
        final Map<EmotionType, int> emotionCounts = {};

        for (final session in daySessions) {
          final state = session['overall_state'] as String? ?? 'stable';
          final emotionType = _mapOverallStateToEmotionType(state);
          emotionCounts[emotionType] = (emotionCounts[emotionType] ?? 0) + 1;

          final stressMood = _getStressMoodFromState(state);
          totalStress += stressMood['stress'] as double;
          totalMood += stressMood['mood'] as double;
        }

        // Obtener la emoción más frecuente del día
        EmotionType? dominantEmotion;
        int maxCount = 0;
        for (final emotionEntry in emotionCounts.entries) {
          if (emotionEntry.value > maxCount) {
            maxCount = emotionEntry.value;
            dominantEmotion = emotionEntry.key;
          }
        }

        final firstSession = daySessions.first;
        final sessionDate = DateTime.parse(firstSession['started_at']);
        final dayDate = DateTime(
          sessionDate.year,
          sessionDate.month,
          sessionDate.day,
        );

        entries.add(
          CalendarEntry(
            date: dayDate,
            emotionType: dominantEmotion ?? EmotionType.neutral,
            averageStress: totalStress / daySessions.length,
            averageMood: totalMood / daySessions.length,
            note: '${daySessions.length} sesión(es) registrada(s)',
          ),
        );
      }

      return entries;
    } catch (e) {
      throw Exception('Failed to get calendar data: $e');
    }
  }

  EmotionType _mapOverallStateToEmotionType(String? state) {
    switch (state) {
      case 'stable':
        return EmotionType.calm;
      case 'anxious':
      case 'stressed':
        return EmotionType.stressed;
      case 'sad':
        return EmotionType.sad;
      case 'nervous':
        return EmotionType.stressed;
      default:
        return EmotionType.neutral;
    }
  }

  // Persons API
  Future<Map<String, dynamic>> getPerson(int personId) async {
    final response = await _makeRequest(
      'GET',
      ApiConstants.personById(personId),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to get person: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> updatePersonPartial(
    int personId,
    Map<String, dynamic> partialData,
  ) async {
    final response = await _makeRequest(
      'PATCH',
      ApiConstants.personById(personId),
      body: partialData,
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      if (response.body.isEmpty) {
        return {'success': true};
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to update person: ${response.statusCode}');
    }
  }

  Future<List<Map<String, dynamic>>> getPersonsList({
    int? limit,
    int? offset,
  }) async {
    String endpoint = ApiConstants.persons;
    final queryParams = <String>[];

    if (limit != null) queryParams.add('limit=$limit');
    if (offset != null) queryParams.add('offset=$offset');

    if (queryParams.isNotEmpty) {
      endpoint += '?${queryParams.join('&')}';
    }

    final response = await _makeRequest('GET', endpoint);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is Map && data.containsKey('results')) {
        return (data['results'] as List).cast<Map<String, dynamic>>();
      } else if (data is List) {
        return data.cast<Map<String, dynamic>>();
      }
      return [];
    } else {
      throw Exception('Failed to get persons: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> createPerson(
    Map<String, dynamic> personData,
  ) async {
    final response = await _makeRequest(
      'POST',
      ApiConstants.persons,
      body: personData,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to create person: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> updatePerson(
    int personId,
    Map<String, dynamic> personData,
  ) async {
    final response = await _makeRequest(
      'PUT',
      ApiConstants.personById(personId),
      body: personData,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to update person: ${response.statusCode}');
    }
  }

  Future<void> deletePerson(int personId) async {
    final response = await _makeRequest(
      'DELETE',
      ApiConstants.personById(personId),
    );

    if (response.statusCode != 204) {
      throw Exception('Failed to delete person: ${response.statusCode}');
    }
  }

  // Sessions
  Future<List<Map<String, dynamic>>> getPersonSessions(int personId) async {
    final response = await _makeRequest(
      'GET',
      ApiConstants.personSessions(personId),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is Map && data.containsKey('results')) {
        return (data['results'] as List).cast<Map<String, dynamic>>();
      } else if (data is List) {
        return data.cast<Map<String, dynamic>>();
      }
      return [];
    } else {
      throw Exception('Failed to get sessions: ${response.statusCode}');
    }
  }

  Future<List<Map<String, dynamic>>> getAllSessions({
    int? limit,
    int? offset,
  }) async {
    // Usar datos simulados si está activado
    if (useMockData) {
      if (kDebugMode) {
        print('📋 Usando datos simulados para sesiones');
      }
      await Future.delayed(const Duration(milliseconds: 400));
      var sessions = MockService.generateMockSessions();
      if (limit != null) {
        sessions = sessions.take(limit).toList();
      }
      return sessions;
    }

    String endpoint = ApiConstants.sessions;
    final queryParams = <String>[];

    if (limit != null) queryParams.add('limit=$limit');
    if (offset != null) queryParams.add('offset=$offset');

    if (queryParams.isNotEmpty) {
      endpoint += '?${queryParams.join('&')}';
    }

    try {
      final response = await _makeRequest('GET', endpoint);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map && data.containsKey('results')) {
          return (data['results'] as List).cast<Map<String, dynamic>>();
        } else if (data is List) {
          return data.cast<Map<String, dynamic>>();
        }
        return [];
      } else {
        throw Exception('Failed to get sessions: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error obteniendo sesiones, usando datos simulados: $e');
      }
      // Si falla, usar datos simulados
      var sessions = MockService.generateMockSessions();
      if (limit != null) {
        sessions = sessions.take(limit).toList();
      }
      return sessions;
    }
  }

  Future<Map<String, dynamic>> getSession(int sessionId) async {
    final response = await _makeRequest(
      'GET',
      ApiConstants.sessionById(sessionId),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to get session: ${response.statusCode}');
    }
  }

  // Alerts
  Future<List<Map<String, dynamic>>> getAlerts({
    int? limit,
    int? offset,
  }) async {
    String endpoint = ApiConstants.alerts;
    final queryParams = <String>[];

    if (limit != null) queryParams.add('limit=$limit');
    if (offset != null) queryParams.add('offset=$offset');

    if (queryParams.isNotEmpty) {
      endpoint += '?${queryParams.join('&')}';
    }

    final response = await _makeRequest('GET', endpoint);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is Map && data.containsKey('results')) {
        return (data['results'] as List).cast<Map<String, dynamic>>();
      } else if (data is List) {
        return data.cast<Map<String, dynamic>>();
      }
      return [];
    } else {
      throw Exception('Failed to get alerts: ${response.statusCode}');
    }
  }

  Future<void> reviewAlert(int alertId) async {
    final response = await _makeRequest(
      'PATCH',
      ApiConstants.alertReview(alertId),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to review alert: ${response.statusCode}');
    }
  }

  Future<List<Map<String, dynamic>>> getPersonAlerts(int personId) async {
    final response = await _makeRequest(
      'GET',
      ApiConstants.personAlerts(personId),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is Map && data.containsKey('results')) {
        return (data['results'] as List).cast<Map<String, dynamic>>();
      } else if (data is List) {
        return data.cast<Map<String, dynamic>>();
      }
      return [];
    } else {
      throw Exception('Failed to get person alerts: ${response.statusCode}');
    }
  }

  // Reports
  Future<Map<String, dynamic>> getDashboard() async {
    final response = await _makeRequest('GET', ApiConstants.dashboard);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to get dashboard: ${response.statusCode}');
    }
  }

  Future<BehaviorReport> getPersonReport(int personId) async {
    final response = await _makeRequest(
      'GET',
      ApiConstants.personReport(personId),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return BehaviorReport.fromJson(data);
    } else {
      throw Exception('Failed to get person report: ${response.statusCode}');
    }
  }

  // Analysis
  Future<Map<String, dynamic>> analyzeImage(String imageBase64) async {
    final response = await _makeRequest(
      'POST',
      ApiConstants.analyze,
      body: {'image': imageBase64},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to analyze image: ${response.statusCode}');
    }
  }

  // Analysis - GET method (para obtener análisis de imagen)
  Future<Map<String, dynamic>> getImageAnalysis(String imageBase64) async {
    // Usar datos simulados si está activado
    if (useMockData) {
      if (kDebugMode) {
        print('🖼️ Usando datos simulados para análisis de imagen');
      }
      return await MockService.simulateImageAnalysis();
    }

    final headers = await _getHeaders();
    final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.analyze}');

    try {
      // Crear request GET con body en formato {"type": "frame", "image": "base64"}
      final request = http.Request('GET', url);
      request.headers.addAll(headers);
      request.body = jsonEncode({'type': 'frame', 'image': imageBase64});

      if (kDebugMode) {
        print('Enviando análisis a: $url');
        print(
          'Body: ${request.body.substring(0, request.body.length > 100 ? 100 : request.body.length)}...',
        );
      }

      final streamedResponse = await request.send().timeout(
        const Duration(milliseconds: ApiConstants.connectTimeout),
      );

      final response = await http.Response.fromStream(streamedResponse);

      if (kDebugMode) {
        print('Respuesta del servidor: ${response.statusCode}');
        print('Body respuesta: ${response.body}');
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data;
      } else {
        final errorBody = response.body.isNotEmpty
            ? response.body
            : 'Sin detalles del error';
        throw Exception('Error ${response.statusCode}: $errorBody');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error en getImageAnalysis, usando datos simulados: $e');
      }
      // Si falla, usar datos simulados
      return await MockService.simulateImageAnalysis();
    }
  }

  NotificationType _mapAlertTypeToNotificationType(String? alertType) {
    switch (alertType) {
      case 'high_sadness':
      case 'high_anxiety':
      case 'high_anger':
        return NotificationType.alert;
      case 'nervous_behavior':
      case 'depressive_posture':
        return NotificationType.support;
      default:
        return NotificationType.reminder;
    }
  }
}
