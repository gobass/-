import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/splash_login.dart';
import 'services/notifications_service.dart';
import 'services/analytics_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationsService.init();
  runApp(const LifeDirectorApp());
}

class LifeDirectorApp extends StatelessWidget {
  const LifeDirectorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Life Director AI',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const SplashLoginScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
} 