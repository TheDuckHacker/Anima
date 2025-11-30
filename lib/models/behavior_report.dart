import 'package:miapp/models/person_list.dart';
import 'package:miapp/models/emotion_scores.dart';
import 'package:miapp/models/recommendation.dart';

class BehaviorReport {
  final PersonList person;
  final int totalSessions;
  final EmotionScores averageEmotions;
  final Map<String, dynamic> stateDistribution;
  final Map<String, dynamic> alertSummary;
  final String overallTendency;
  final Recommendation recommendation;

  BehaviorReport({
    required this.person,
    required this.totalSessions,
    required this.averageEmotions,
    required this.stateDistribution,
    required this.alertSummary,
    required this.overallTendency,
    required this.recommendation,
  });

  factory BehaviorReport.fromJson(Map<String, dynamic> json) {
    return BehaviorReport(
      person: PersonList.fromJson(json['person'] as Map<String, dynamic>),
      totalSessions: json['total_sessions'] as int? ?? 0,
      averageEmotions: EmotionScores.fromJson(
        json['average_emotions'] as Map<String, dynamic>,
      ),
      stateDistribution:
          json['state_distribution'] as Map<String, dynamic>? ?? {},
      alertSummary: json['alert_summary'] as Map<String, dynamic>? ?? {},
      overallTendency: json['overall_tendency'] as String? ?? '',
      recommendation: Recommendation.fromJson(
        json['recommendation'] as Map<String, dynamic>,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'person': person.toJson(),
      'total_sessions': totalSessions,
      'average_emotions': averageEmotions.toJson(),
      'state_distribution': stateDistribution,
      'alert_summary': alertSummary,
      'overall_tendency': overallTendency,
      'recommendation': recommendation.toJson(),
    };
  }
}

