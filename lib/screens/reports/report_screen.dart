import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miapp/core/constants/app_colors.dart';
import 'package:miapp/models/behavior_report.dart';
import 'package:miapp/providers/auth_provider.dart';
import 'package:miapp/services/api_service.dart';
import 'package:miapp/widgets/loading_overlay.dart';
import 'package:intl/intl.dart';

class ReportScreen extends ConsumerStatefulWidget {
  final int? personId;

  const ReportScreen({super.key, this.personId});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  BehaviorReport? _report;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final apiService = ApiService();
      int? personId = widget.personId;

      // Si no se proporcionó un personId, buscar la persona asociada al usuario
      if (personId == null) {
        final user = ref.read(authProvider).user;
        if (user == null) {
          throw Exception('Usuario no autenticado');
        }

        // Obtener todas las personas y buscar por email
        final persons = await apiService.getPersonsList();
        Map<String, dynamic>? foundPerson;

        try {
          foundPerson = persons.firstWhere((p) => p['email'] == user.email);
        } catch (e) {
          // No se encontró la persona
          foundPerson = null;
        }

        if (foundPerson == null || foundPerson.isEmpty) {
          throw Exception(
            'No se encontró una persona asociada a tu cuenta. '
            'Contacta al administrador para crear tu perfil de persona.',
          );
        }

        personId = foundPerson['id'] as int?;
        if (personId == null) {
          throw Exception('No se pudo obtener el ID de la persona');
        }
      }

      final report = await apiService.getPersonReport(personId);
      setState(() {
        _report = report;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reporte de Comportamiento'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadReport),
        ],
      ),
      body: LoadingOverlay(
        isLoading: _isLoading,
        child: _error != null
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: AppColors.emotionStressed,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _error!,
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadReport,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              )
            : _report == null
            ? const Center(child: Text('No hay datos disponibles'))
            : RefreshIndicator(
                onRefresh: _loadReport,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPersonCard(),
                      const SizedBox(height: 16),
                      _buildSummaryCard(),
                      const SizedBox(height: 16),
                      _buildEmotionsCard(),
                      const SizedBox(height: 16),
                      _buildStateDistributionCard(),
                      const SizedBox(height: 16),
                      _buildRecommendationCard(),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildPersonCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppColors.primaryBlue,
              child: Text(
                _report!.person.fullName[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _report!.person.fullName,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _report!.person.email,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (_report!.person.dateJoined != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Miembro desde: ${DateFormat('dd/MM/yyyy').format(_report!.person.dateJoined!)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Resumen', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  'Sesiones',
                  '${_report!.totalSessions}',
                  Icons.analytics,
                  AppColors.primaryBlue,
                ),
                _buildStatItem(
                  'Tendencia',
                  _report!.overallTendency,
                  Icons.trending_up,
                  AppColors.primaryPurple,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _buildEmotionsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Promedio de Emociones',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildEmotionBar(
              'Feliz',
              _report!.averageEmotions.happy,
              AppColors.emotionHappy,
            ),
            const SizedBox(height: 12),
            _buildEmotionBar(
              'Triste',
              _report!.averageEmotions.sad,
              AppColors.emotionSad,
            ),
            const SizedBox(height: 12),
            _buildEmotionBar(
              'Enojado',
              _report!.averageEmotions.angry,
              AppColors.emotionStressed,
            ),
            const SizedBox(height: 12),
            _buildEmotionBar(
              'Miedo',
              _report!.averageEmotions.fear,
              AppColors.primaryPurple,
            ),
            const SizedBox(height: 12),
            _buildEmotionBar(
              'Sorpresa',
              _report!.averageEmotions.surprise,
              AppColors.primaryTurquoise,
            ),
            const SizedBox(height: 12),
            _buildEmotionBar(
              'Disgusto',
              _report!.averageEmotions.disgust,
              AppColors.stressMedium,
            ),
            const SizedBox(height: 12),
            _buildEmotionBar(
              'Neutral',
              _report!.averageEmotions.neutral,
              AppColors.emotionNeutral,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmotionBar(String label, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(
              '${(value * 100).toStringAsFixed(1)}%',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: value,
          backgroundColor: color.withValues(alpha: 0.2),
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 8,
        ),
      ],
    );
  }

  Widget _buildStateDistributionCard() {
    if (_report!.stateDistribution.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Distribución de Estados',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ..._report!.stateDistribution.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(entry.key),
                    Text(
                      entry.value.toString(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationCard() {
    return Card(
      color: AppColors.lightBlue,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.lightbulb, color: AppColors.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Recomendación',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Nivel: ${_report!.recommendation.level}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _report!.recommendation.message,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (_report!.recommendation.suggestions.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Sugerencias:',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ..._report!.recommendation.suggestions.map((suggestion) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        size: 20,
                        color: AppColors.primaryBlue,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(suggestion)),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}
