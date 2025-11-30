class Metric {
  final String id;
  final DateTime date;
  final double stress; // 0.0 a 1.0
  final double mood; // 0.0 a 1.0
  final double energy; // 0.0 a 1.0
  final double fatigue; // 0.0 a 1.0
  final Map<String, dynamic>? additionalData;

  Metric({
    required this.id,
    required this.date,
    required this.stress,
    required this.mood,
    required this.energy,
    required this.fatigue,
    this.additionalData,
  });

  factory Metric.fromJson(Map<String, dynamic> json) {
    return Metric(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      stress: (json['stress'] as num).toDouble(),
      mood: (json['mood'] as num).toDouble(),
      energy: (json['energy'] as num).toDouble(),
      fatigue: (json['fatigue'] as num).toDouble(),
      additionalData: json['additional_data'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'stress': stress,
      'mood': mood,
      'energy': energy,
      'fatigue': fatigue,
      'additional_data': additionalData,
    };
  }
}

