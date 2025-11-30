class AnalysisSession {
  final int id;
  final String personName;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final String? duration;
  final String? overallState; // stable, anxious, sad, stressed, nervous

  AnalysisSession({
    required this.id,
    required this.personName,
    this.startedAt,
    this.endedAt,
    this.duration,
    this.overallState,
  });

  factory AnalysisSession.fromJson(Map<String, dynamic> json) {
    return AnalysisSession(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      personName: json['person_name'] as String? ?? '',
      startedAt: json['started_at'] != null
          ? DateTime.parse(json['started_at'] as String)
          : null,
      endedAt: json['ended_at'] != null
          ? DateTime.parse(json['ended_at'] as String)
          : null,
      duration: json['duration'] as String?,
      overallState: json['overall_state'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'person_name': personName,
      if (startedAt != null) 'started_at': startedAt?.toIso8601String(),
      if (endedAt != null) 'ended_at': endedAt?.toIso8601String(),
      if (duration != null) 'duration': duration,
      if (overallState != null) 'overall_state': overallState,
    };
  }
}

