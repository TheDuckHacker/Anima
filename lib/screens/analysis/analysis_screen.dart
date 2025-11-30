import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:miapp/core/constants/app_colors.dart';
import 'package:miapp/models/emotion_state.dart';
import 'package:miapp/providers/auth_provider.dart';
import 'package:miapp/providers/emotion_provider.dart';
import 'package:miapp/providers/metrics_provider.dart';
import 'package:miapp/providers/calendar_provider.dart';
import 'package:miapp/services/api_service.dart';
import 'package:miapp/widgets/loading_overlay.dart';
import 'package:permission_handler/permission_handler.dart';

class AnalysisScreen extends ConsumerStatefulWidget {
  const AnalysisScreen({super.key});

  @override
  ConsumerState<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends ConsumerState<AnalysisScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  Map<String, dynamic>? _analysisResult;
  bool _isAnalyzing = false;
  String? _error;

  Future<void> _requestCameraPermission() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Se necesita permiso de cámara para tomar fotos'),
            backgroundColor: AppColors.emotionStressed,
          ),
        );
      }
      return;
    }
  }

  Future<void> _takePicture() async {
    await _requestCameraPermission();

    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _analysisResult = null;
          _error = null;
        });
        _analyzeImage();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al tomar foto: $e'),
            backgroundColor: AppColors.emotionStressed,
          ),
        );
      }
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _analysisResult = null;
          _error = null;
        });
        _analyzeImage();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al seleccionar imagen: $e'),
            backgroundColor: AppColors.emotionStressed,
          ),
        );
      }
    }
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null) return;

    setState(() {
      _isAnalyzing = true;
      _error = null;
    });

    try {
      // Convertir imagen a base64
      final imageBytes = await _selectedImage!.readAsBytes();
      final base64Image = base64Encode(imageBytes);

      // Obtener personId del usuario
      final user = ref.read(authProvider).user;
      if (user == null) {
        throw Exception('Usuario no autenticado');
      }

      final apiService = ApiService();

      // Buscar la persona asociada
      final persons = await apiService.getPersonsList();
      Map<String, dynamic>? foundPerson;

      try {
        foundPerson = persons.firstWhere((p) => p['email'] == user.email);
      } catch (e) {
        throw Exception(
          'No se encontró una persona asociada a tu cuenta. '
          'Contacta al administrador para crear tu perfil de persona.',
        );
      }

      final personId = foundPerson['id'] as int?;
      if (personId == null) {
        throw Exception('No se pudo obtener el ID de la persona');
      }

      // Analizar imagen usando GET con formato {"type": "frame", "image": "base64"}
      final result = await apiService.getImageAnalysis(base64Image);

      setState(() {
        _analysisResult = result;
        _isAnalyzing = false;
      });

      // Actualizar el estado emocional si está disponible
      if (result.containsKey('emotion') ||
          result.containsKey('overall_state')) {
        await ref.read(emotionProvider.notifier).loadCurrentEmotion();
      }

      // Esperar un poco para que el backend procese la sesión
      await Future.delayed(const Duration(seconds: 1));

      // Recargar métricas
      await ref.read(metricsProvider.notifier).loadDailyMetrics();

      // Recargar calendario
      await ref.read(calendarProvider.notifier).loadCalendarData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Análisis completado exitosamente'),
            backgroundColor: AppColors.emotionHappy,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isAnalyzing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al analizar: $_error'),
            backgroundColor: AppColors.emotionStressed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Análisis Emocional')),
      body: LoadingOverlay(
        isLoading: _isAnalyzing,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_selectedImage != null) ...[
                Card(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      _selectedImage!,
                      height: 300,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ] else ...[
                Card(
                  child: SizedBox(
                    height: 300,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.camera_alt,
                            size: 64,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Toma una foto o selecciona una imagen',
                            style: Theme.of(context).textTheme.bodyLarge,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _takePicture,
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Tomar Foto'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickFromGallery,
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Galería'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Card(
                  color: AppColors.emotionStressed.withValues(alpha: 0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: AppColors.emotionStressed,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _error!,
                            style: const TextStyle(
                              color: AppColors.emotionStressed,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (_analysisResult != null) ...[
                const SizedBox(height: 24),
                _buildAnalysisResults(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnalysisResults() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resultados del Análisis',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            // Mostrar todos los campos del resultado
            ..._analysisResult!.entries.map((entry) {
              if (entry.key == 'emotion') {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildEmotionResult(entry.value),
                );
              } else if (entry.key == 'overall_state') {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildStateResult(entry.value),
                );
              } else if (entry.key == 'posture') {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildPostureResult(entry.value),
                );
              } else if (entry.key == 'scores') {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildScoresResult(entry.value),
                );
              } else {
                // Mostrar otros campos que no tienen widget específico
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildGenericResult(entry.key, entry.value),
                );
              }
            }).toList(),
            // Mostrar JSON completo en modo debug
            if (const bool.fromEnvironment('dart.vm.product') == false) ...[
              const Divider(),
              const SizedBox(height: 8),
              Text(
                'Datos completos (debug):',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SelectableText(
                  _analysisResult.toString(),
                  style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGenericResult(String key, dynamic value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.primaryBlue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  key.replaceAll('_', ' ').toUpperCase(),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  value.toString(),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmotionResult(dynamic emotion) {
    String emotionText = emotion.toString();
    EmotionType? emotionType;

    if (emotion is String) {
      switch (emotion.toLowerCase()) {
        case 'happy':
        case 'feliz':
          emotionType = EmotionType.happy;
          break;
        case 'sad':
        case 'triste':
          emotionType = EmotionType.sad;
          break;
        case 'stressed':
        case 'estresado':
          emotionType = EmotionType.stressed;
          break;
        case 'calm':
        case 'tranquilo':
          emotionType = EmotionType.calm;
          break;
        default:
          emotionType = EmotionType.neutral;
      }
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: emotionType?.color.withValues(alpha: 0.1) ?? AppColors.lightBlue,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          if (emotionType != null)
            Icon(emotionType.iconData, color: emotionType.color, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Emoción Detectada',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  emotionType?.label ?? emotionText,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: emotionType?.color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStateResult(dynamic state) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.psychology, color: AppColors.primaryBlue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estado General',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  state.toString(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostureResult(dynamic posture) {
    if (posture is! Map) return const SizedBox.shrink();

    final detected = <String>[];
    if (posture['head_down'] == true) detected.add('Cabeza baja');
    if (posture['shoulders_shrugged'] == true)
      detected.add('Hombros encogidos');
    if (posture['hands_on_face'] == true) detected.add('Manos en cara');

    if (detected.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.emotionHappy.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.emotionHappy),
            SizedBox(width: 12),
            Text('Postura normal detectada'),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.emotionStressed.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.accessibility_new, color: AppColors.emotionStressed),
              SizedBox(width: 12),
              Text(
                'Postura Detectada',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...detected.map(
            (item) => Padding(
              padding: const EdgeInsets.only(left: 24, top: 4),
              child: Text('• $item'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoresResult(dynamic scores) {
    if (scores is! Map) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Scores de Emociones',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        ...scores.entries.map((entry) {
          final value = entry.value is num
              ? (entry.value as num).toDouble()
              : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(entry.key.toString()),
                Text(
                  '${(value * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
