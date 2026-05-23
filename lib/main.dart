import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_state.dart';
import 'routes.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';
import 'widgets/petpal_background.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://kvizwhvrkuuqpaikgcpz.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imt2aXp3aHZya3V1cXBhaWtnY3B6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzgwMzQyMjYsImV4cCI6MjA5MzYxMDIyNn0.ciU4i8_OJUQCvmYIvM1RnnA_D3Bc6Z1spXkmdP_fI4Q',
  );
  // Quick connectivity check - prints result to console
  try {
    await Supabase.instance.client
        .from('profiles')
        .select('id')
        .limit(1)
        .execute();
    // ignore: avoid_print
    print('Supabase connected OK');
  } catch (e) {
    // ignore: avoid_print
    print('Supabase connectivity check exception: $e');
  }
  final navigatorKey = GlobalKey<NavigatorState>();
  final notificationService = NotificationService();
  notificationService.setNavigatorKey(navigatorKey);
  await notificationService.initialize();
  await notificationService.requestPermissions();
  runApp(PetPalApp(notificationService: notificationService, navigatorKey: navigatorKey));
}

class PetPalApp extends StatelessWidget {
  const PetPalApp({super.key, required this.notificationService, required this.navigatorKey});

  final NotificationService notificationService;
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(notificationService),
      child: MaterialApp(
        title: 'PetPal',
        debugShowCheckedModeBanner: false,
        theme: buildPetPalTheme(),
        navigatorKey: navigatorKey,
        builder: (context, child) => PetPalBackground(
          child: child ?? const SizedBox.shrink(),
        ),
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (_) => const SplashScreen(),
          AppRoutes.login: (_) => const LoginScreen(),
          AppRoutes.register: (_) => const RegisterScreen(),
          AppRoutes.home: (context) {
            final args = ModalRoute.of(context)?.settings.arguments;
            return HomeScreen(initialTab: args is int ? args : null);
          },
        },
      ),
    );
  }
}
