import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // TEMPORARY PURGE for corrupted SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
  print('DEBUG: SharedPreferences cleared');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FunXRush',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF22C55E),
        fontFamily: 'Roboto', // Defaulting to Roboto, User can add custom fonts later
      ),
      home: const SplashScreen(),
    );
  }
}
