import 'package:flutter/material.dart';
import 'package:miapp/core/constants/app_colors.dart';
import 'package:miapp/models/emotion_state.dart';

class EmotionCard extends StatelessWidget {
  final EmotionState emotion;

  const EmotionCard({super.key, required this.emotion});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: emotion.type.color.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: emotion.type.color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: emotion.type.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _getEmotionIcon(),
                    color: emotion.type.color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        emotion.type.label,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: emotion.type.color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getIntensityMessage(emotion.intensity),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (emotion.recommendation != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.lightBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: AppColors.primaryBlue,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        emotion.recommendation!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getEmotionIcon() {
    switch (emotion.type) {
      case EmotionType.happy:
        return Icons.sentiment_very_satisfied;
      case EmotionType.calm:
        return Icons.self_improvement;
      case EmotionType.neutral:
        return Icons.sentiment_neutral;
      case EmotionType.sad:
        return Icons.sentiment_very_dissatisfied;
      case EmotionType.stressed:
        return Icons.psychology;
    }
  }

  String _getIntensityMessage(double intensity) {
    if (intensity >= 0.8) {
      return 'Estado bastante marcado';
    } else if (intensity >= 0.6) {
      return 'Estado un poco más presente';
    } else if (intensity >= 0.4) {
      return 'Estado moderado';
    } else {
      return 'Estado suave';
    }
  }
}
