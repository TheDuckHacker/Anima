import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miapp/models/emotion_state.dart';
import 'package:miapp/services/api_service.dart';

class EmotionNotifier extends StateNotifier<EmotionState?> {
  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  EmotionNotifier() : super(null) {
    loadCurrentEmotion();
  }

  Future<void> loadCurrentEmotion() async {
    if (_isLoading) return;
    
    _isLoading = true;
    try {
      final emotion = await _apiService.getCurrentEmotion();
      state = emotion;
    } catch (e) {
      // Si falla, mantener el estado actual o null
      state = null;
    } finally {
      _isLoading = false;
    }
  }

  void setEmotion(EmotionState emotion) {
    state = emotion;
  }
}

final emotionProvider = StateNotifierProvider<EmotionNotifier, EmotionState?>((ref) {
  return EmotionNotifier();
});

