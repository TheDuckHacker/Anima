import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miapp/models/metric.dart';
import 'package:miapp/services/api_service.dart';

class MetricsNotifier extends StateNotifier<List<Metric>> {
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  String? _error;

  MetricsNotifier() : super([]) {
    loadDailyMetrics();
  }

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadDailyMetrics({DateTime? date}) async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;

    try {
      if (kDebugMode) {
        print('Cargando métricas diarias...');
      }

      final metrics = await _apiService.getDailyMetrics(date: date);
      state = metrics;

      if (kDebugMode) {
        print('Métricas cargadas: ${metrics.length}');
      }
    } catch (e) {
      _error = e.toString();
      if (kDebugMode) {
        print('Error cargando métricas: $e');
      }
      // Si falla, mantener lista vacía
      state = [];
    } finally {
      _isLoading = false;
    }
  }

  void addMetric(Metric metric) {
    state = [...state, metric];
  }
}

final metricsProvider = StateNotifierProvider<MetricsNotifier, List<Metric>>((
  ref,
) {
  return MetricsNotifier();
});
