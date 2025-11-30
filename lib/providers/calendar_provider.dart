import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miapp/models/calendar_entry.dart';
import 'package:miapp/services/api_service.dart';

class CalendarNotifier extends StateNotifier<List<CalendarEntry>> {
  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  CalendarNotifier() : super([]) {
    final now = DateTime.now();
    final startDate = DateTime(now.year, now.month - 1, 1);
    final endDate = DateTime(now.year, now.month + 1, 31);
    loadCalendarData(startDate: startDate, endDate: endDate);
  }

  Future<void> loadCalendarData({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (_isLoading) return;

    _isLoading = true;
    try {
      final entries = await _apiService.getCalendarData(
        startDate: startDate,
        endDate: endDate,
      );
      state = entries;
    } catch (e) {
      // Si falla, mantener lista vacía
      state = [];
    } finally {
      _isLoading = false;
    }
  }

  CalendarEntry? getEntryForDate(DateTime date) {
    try {
      return state.firstWhere(
        (entry) =>
            entry.date.year == date.year &&
            entry.date.month == date.month &&
            entry.date.day == date.day,
      );
    } catch (e) {
      return null;
    }
  }
}

final calendarProvider =
    StateNotifierProvider<CalendarNotifier, List<CalendarEntry>>((ref) {
      return CalendarNotifier();
    });
