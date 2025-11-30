import 'package:flutter/material.dart';
import 'package:miapp/core/constants/app_colors.dart';

enum EmotionType { happy, neutral, sad, stressed, calm }

extension EmotionTypeExtension on EmotionType {
  String get label {
    switch (this) {
      case EmotionType.happy:
        return 'Feliz';
      case EmotionType.neutral:
        return 'Neutral';
      case EmotionType.sad:
        return 'Triste';
      case EmotionType.stressed:
        return 'Estresado';
      case EmotionType.calm:
        return 'Tranquilo';
    }
  }

  Color get color {
    switch (this) {
      case EmotionType.happy:
        return AppColors.emotionHappy;
      case EmotionType.neutral:
        return AppColors.emotionNeutral;
      case EmotionType.sad:
        return AppColors.emotionSad;
      case EmotionType.stressed:
        return AppColors.emotionStressed;
      case EmotionType.calm:
        return AppColors.emotionCalm;
    }
  }

  String get icon {
    switch (this) {
      case EmotionType.happy:
        return '😊';
      case EmotionType.neutral:
        return '😐';
      case EmotionType.sad:
        return '😢';
      case EmotionType.stressed:
        return '😰';
      case EmotionType.calm:
        return '😌';
    }
  }

  IconData get iconData {
    switch (this) {
      case EmotionType.happy:
        return Icons.sentiment_very_satisfied;
      case EmotionType.neutral:
        return Icons.sentiment_neutral;
      case EmotionType.sad:
        return Icons.sentiment_very_dissatisfied;
      case EmotionType.stressed:
        return Icons.psychology;
      case EmotionType.calm:
        return Icons.self_improvement;
    }
  }
}

class EmotionState {
  final String id;
  final EmotionType type;
  final double intensity; // 0.0 a 1.0
  final DateTime timestamp;
  final String? recommendation;
  final Map<String, dynamic>? metadata;

  EmotionState({
    required this.id,
    required this.type,
    required this.intensity,
    required this.timestamp,
    this.recommendation,
    this.metadata,
  });

  factory EmotionState.fromJson(Map<String, dynamic> json) {
    return EmotionState(
      id: json['id'] as String,
      type: EmotionType.values.firstWhere(
        (e) => e.name == json['type'] as String,
        orElse: () => EmotionType.neutral,
      ),
      intensity: (json['intensity'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      recommendation: json['recommendation'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'intensity': intensity,
      'timestamp': timestamp.toIso8601String(),
      'recommendation': recommendation,
      'metadata': metadata,
    };
  }
}
