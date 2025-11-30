import 'package:flutter/material.dart';

class AppColors {
  // Colores principales - tonos azules claros y verdes claros del icono
  static const Color primaryBlue = Color(0xFF81D4FA); // Azul claro
  static const Color primaryGreen = Color(0xFFAED581); // Verde claro
  static const Color primaryPurple = Color(0xFF7B68EE); // Mantener para compatibilidad
  static const Color primaryTurquoise = Color(0xFF40E0D0);
  
  // Colores secundarios
  static const Color lightBlue = Color(0xFFE3F2FD);
  static const Color lightPurple = Color(0xFFF3E5F5);
  static const Color lightTurquoise = Color(0xFFE0F7FA);
  
  // Colores de estado emocional
  static const Color emotionHappy = Color(0xFF4CAF50);
  static const Color emotionNeutral = Color(0xFFFFC107);
  static const Color emotionSad = Color(0xFF2196F3);
  static const Color emotionStressed = Color(0xFFF44336);
  static const Color emotionCalm = Color(0xFF9C27B0);
  
  // Colores de métricas
  static const Color stressHigh = Color(0xFFE53935);
  static const Color stressMedium = Color(0xFFFF9800);
  static const Color stressLow = Color(0xFF4CAF50);
  
  // Colores de fondo
  static const Color backgroundLight = Color(0xFFF5F7FA);
  static const Color backgroundCard = Colors.white;
  
  // Colores de texto
  static const Color textPrimary = Color(0xFF2C3E50);
  static const Color textSecondary = Color(0xFF7F8C8D);
  
  // Gradientes
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryBlue, primaryGreen],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static const LinearGradient emotionGradient = LinearGradient(
    colors: [primaryTurquoise, primaryBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

