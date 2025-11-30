import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:miapp/core/theme/app_theme.dart';
import 'package:miapp/screens/auth/login_screen.dart';
import 'package:miapp/screens/home/home_screen.dart';
import 'package:miapp/screens/splash_screen.dart';
import 'package:miapp/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar formato de fechas para español
  await initializeDateFormatting('es', null);

  // Inicializar notificaciones locales (con manejo de errores)
  try {
    await NotificationService.initialize();
  } catch (e) {
    // Si falla la inicialización, la app puede continuar
    debugPrint('Error al inicializar notificaciones: $e');
  }

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Anima',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}
