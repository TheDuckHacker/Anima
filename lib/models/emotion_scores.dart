class EmotionScores {
  final double happy;
  final double sad;
  final double angry;
  final double fear;
  final double surprise;
  final double disgust;
  final double neutral;

  EmotionScores({
    required this.happy,
    required this.sad,
    required this.angry,
    required this.fear,
    required this.surprise,
    required this.disgust,
    required this.neutral,
  });

  factory EmotionScores.fromJson(Map<String, dynamic> json) {
    return EmotionScores(
      happy: (json['happy'] as num?)?.toDouble() ?? 0.0,
      sad: (json['sad'] as num?)?.toDouble() ?? 0.0,
      angry: (json['angry'] as num?)?.toDouble() ?? 0.0,
      fear: (json['fear'] as num?)?.toDouble() ?? 0.0,
      surprise: (json['surprise'] as num?)?.toDouble() ?? 0.0,
      disgust: (json['disgust'] as num?)?.toDouble() ?? 0.0,
      neutral: (json['neutral'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'happy': happy,
      'sad': sad,
      'angry': angry,
      'fear': fear,
      'surprise': surprise,
      'disgust': disgust,
      'neutral': neutral,
    };
  }
}

