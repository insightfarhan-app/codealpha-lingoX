import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:lingo_x/firesbase/auth_wrapper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  runApp(const LingoXApp());
}

class LingoXApp extends StatelessWidget {
  const LingoXApp({super.key});

  @override
  Widget build(BuildContext context) {
    const darkBg = Color(0xFF121212);
    const electricBlue = Color(0xFF3B82F6);
    const neonGreen = Color(0xFF22C55E);

    return MaterialApp(
      title: 'LingoX',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: electricBlue,
          brightness: Brightness.dark,
          primary: electricBlue,
          secondary: neonGreen,
          background: darkBg,
          surface: const Color(0xFF1A1A1A),
        ),
        scaffoldBackgroundColor: darkBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          foregroundColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          color: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
          headlineMedium: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          bodyMedium: TextStyle(fontSize: 16, color: Colors.white70),
        ),
      ),
      home: AuthWrapper(),
    );
  }
}
