class Recommendation {
  final String level;
  final String message;
  final List<String> suggestions;

  Recommendation({
    required this.level,
    required this.message,
    required this.suggestions,
  });

  factory Recommendation.fromJson(Map<String, dynamic> json) {
    return Recommendation(
      level: json['level'] as String? ?? '',
      message: json['message'] as String? ?? '',
      suggestions: (json['suggestions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'level': level,
      'message': message,
      'suggestions': suggestions,
    };
  }
}

