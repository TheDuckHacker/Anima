import 'package:miapp/models/emotion_state.dart';

class CalendarEntry {
  final DateTime date;
  final EmotionType? emotionType;
  final double? averageStress;
  final double? averageMood;
  final String? note;
  final List<String>? tags;

  CalendarEntry({
    required this.date,
    this.emotionType,
    this.averageStress,
    this.averageMood,
    this.note,
    this.tags,
  });

  factory CalendarEntry.fromJson(Map<String, dynamic> json) {
    return CalendarEntry(
      date: DateTime.parse(json['date'] as String),
      emotionType: json['emotion_type'] != null
          ? EmotionType.values.firstWhere(
              (e) => e.name == json['emotion_type'] as String,
              orElse: () => EmotionType.neutral,
            )
          : null,
      averageStress: json['average_stress'] != null
          ? (json['average_stress'] as num).toDouble()
          : null,
      averageMood: json['average_mood'] != null
          ? (json['average_mood'] as num).toDouble()
          : null,
      note: json['note'] as String?,
      tags: json['tags'] != null
          ? List<String>.from(json['tags'] as List)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'emotion_type': emotionType?.name,
      'average_stress': averageStress,
      'average_mood': averageMood,
      'note': note,
      'tags': tags,
    };
  }
}

