class ApiConstants {
  // URL del backend
  static const String baseUrl = 'https://correct-grouse-smoothly.ngrok-free.app/api';
  
  // Endpoints de autenticación
  static const String login = '/auth/login/';
  static const String register = '/auth/register/';
  static const String logout = '/auth/logout/';
  static const String changePassword = '/auth/change-password/';
  static const String refreshToken = '/auth/refresh/';
  static const String authProfile = '/auth/profile/';
  
  // Endpoints de personas
  static const String persons = '/persons/';
  static String personById(int id) => '/persons/$id/';
  
  // Endpoints de sesiones
  static String personSessions(int personId) => '/persons/$personId/sessions/';
  static const String sessions = '/sessions/';
  static String sessionById(int sessionId) => '/sessions/$sessionId/';
  
  // Endpoints de alertas
  static const String alerts = '/alerts/';
  static String alertReview(int alertId) => '/alerts/$alertId/review/';
  static String personAlerts(int personId) => '/persons/$personId/alerts/';
  
  // Endpoints de reportes
  static const String dashboard = '/dashboard/';
  static String personReport(int personId) => '/persons/$personId/report/';
  
  // Endpoints de análisis
  static const String analyze = '/analyze/';
  
  // WebSocket
  static String wsAnalysis(int personId) => 'ws://correct-grouse-smoothly.ngrok-free.app/ws/analysis/$personId/';
  
  // Headers
  static const String contentType = 'application/json';
  static const String authorization = 'Authorization';
  static const String bearer = 'Bearer';
  
  // Timeouts
  static const int connectTimeout = 30000; // 30 segundos
  static const int receiveTimeout = 30000;
}

