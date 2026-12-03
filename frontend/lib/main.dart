import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const KopiKitaApp());
}

class KopiKitaApp extends StatelessWidget {
  const KopiKitaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KopiKita',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB76E8A),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF7FA),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}