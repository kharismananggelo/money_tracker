import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MoneyTracker',
      theme: ThemeData(
        // Primary Color
        primaryColor: const Color(0xFF6C63FF),
        primarySwatch: MaterialColor(0xFF6C63FF, {
          50: const Color(0xFFE8E7FF),
          100: const Color(0xFFC5C3FF),
          200: const Color(0xFFA29EFF),
          300: const Color(0xFF7F7AFF),
          400: const Color(0xFF6C63FF),
          500: const Color(0xFF594BFF),
          600: const Color(0xFF4633FF),
          700: const Color(0xFF331BFF),
          800: const Color(0xFF2003FF),
          900: const Color(0xFF0D00EB),
        }),
        
        // Scaffold Background
        scaffoldBackgroundColor: const Color(0xFFF8F9FF),
        
        // App Bar Theme
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF6C63FF),
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        
        // Font
        fontFamily: 'Poppins',
        
        // Text
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF333333),
          ),
          titleMedium: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Color(0xFF333333),
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            color: Color(0xFF555555),
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            color: Color(0xFF777777),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}