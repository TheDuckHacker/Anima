import 'package:flutter/material.dart';
import 'package:miapp/core/constants/app_colors.dart';

class MetricCard extends StatelessWidget {
  final String title;
  final double value; // 0.0 a 1.0
  final IconData icon;
  final Color color;

  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  Color _getColorForValue(double value) {
    if (value > 0.7) return AppColors.stressHigh;
    if (value > 0.4) return AppColors.stressMedium;
    return AppColors.stressLow;
  }

  @override
  Widget build(BuildContext context) {
    final percentage = (value * 100).toInt();
    final displayColor = title.toLowerCase().contains('estrés') ||
            title.toLowerCase().contains('cansancio')
        ? _getColorForValue(value)
        : color;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: displayColor, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '$percentage%',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: displayColor,
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(displayColor),
                minHeight: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

