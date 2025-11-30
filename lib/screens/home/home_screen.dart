import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miapp/core/constants/app_colors.dart';
import 'package:miapp/core/constants/app_strings.dart';
import 'package:miapp/models/emotion_state.dart';
import 'package:miapp/providers/auth_provider.dart';
import 'package:miapp/providers/emotion_provider.dart';
import 'package:miapp/providers/metrics_provider.dart';
import 'package:miapp/screens/calendar/calendar_screen.dart';
import 'package:miapp/screens/metrics/metrics_screen.dart';
import 'package:miapp/screens/notifications/notifications_screen.dart';
import 'package:miapp/screens/profile/profile_screen.dart';
import 'package:miapp/widgets/emotion_card.dart';
import 'package:miapp/widgets/metric_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Buenos días';
    } else if (hour < 18) {
      return 'Buenas tardes';
    } else {
      return 'Buenas noches';
    }
  }

  String _getEmotionalMessage(EmotionState? emotionState) {
    if (emotionState == null) {
      return 'Esperamos que tengas un excelente día.';
    }

    switch (emotionState.type) {
      case EmotionType.happy:
        return '¡Qué genial verte tan feliz! Sigue así, estás haciendo un gran trabajo cuidando de ti mismo.';
      case EmotionType.calm:
        return 'Te ves muy tranquilo hoy. Es un estado perfecto para mantener el equilibrio emocional.';
      case EmotionType.neutral:
        return 'Estás en un estado neutral. Es un buen momento para reflexionar y cuidar tu bienestar.';
      case EmotionType.sad:
        return 'Veo que estás pasando por un momento difícil. Recuerda que es válido sentirse así y que no estás solo.';
      case EmotionType.stressed:
        return 'Parece que estás experimentando algo de estrés. Tómate un momento para respirar y relajarte.';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final emotionState = ref.watch(emotionProvider);
    final metrics = ref.watch(metricsProvider);
    final metricsNotifier = ref.read(metricsProvider.notifier);
    // Obtener la métrica más reciente (última hora del día)
    final todayMetric = metrics.isNotEmpty ? metrics.last : null;

    final userName = authState.user?.displayName ?? 'Usuario';
    final greeting = _getGreeting();
    final emotionalMessage = _getEmotionalMessage(emotionState);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(emotionProvider.notifier).loadCurrentEmotion();
          await ref.read(metricsProvider.notifier).loadDailyMetrics();
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Saludo personalizado minimalista
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$greeting,',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    userName,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Mensaje emocional minimalista
              Text(
                emotionalMessage,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              if (emotionState != null) ...[
                EmotionCard(emotion: emotionState),
                const SizedBox(height: 16),
              ] else ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.sentiment_neutral,
                          size: 48,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No hay datos emocionales disponibles',
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.dailyMetrics,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const MetricsScreen(),
                        ),
                      );
                    },
                    child: const Text(AppStrings.viewHistory),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (todayMetric != null) ...[
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.1,
                  children: [
                    MetricCard(
                      title: AppStrings.stress,
                      value: todayMetric.stress,
                      icon: Icons.trending_up,
                      color: AppColors.stressHigh,
                    ),
                    MetricCard(
                      title: AppStrings.mood,
                      value: todayMetric.mood,
                      icon: Icons.mood,
                      color: AppColors.emotionHappy,
                    ),
                    MetricCard(
                      title: AppStrings.energy,
                      value: todayMetric.energy,
                      icon: Icons.bolt,
                      color: AppColors.primaryTurquoise,
                    ),
                    MetricCard(
                      title: AppStrings.fatigue,
                      value: todayMetric.fatigue,
                      icon: Icons.bedtime,
                      color: AppColors.stressMedium,
                    ),
                  ],
                ),
              ] else ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.bar_chart_outlined,
                          size: 48,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No hay métricas disponibles para hoy',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Realiza un análisis de imagen para generar métricas',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                          textAlign: TextAlign.center,
                        ),
                        if (metricsNotifier.error != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.emotionStressed.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: AppColors.emotionStressed,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Error: ${metricsNotifier.error}',
                                    style: const TextStyle(
                                      color: AppColors.emotionStressed,
                                      fontSize: 12,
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
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              // Ya estamos en Home
              break;
            case 1:
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const CalendarScreen()));
              break;
            case 2:
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today),
            label: 'Calendario',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
