import 'package:flutter/material.dart';
import 'shared/navigation/bottom_nav.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Level Up',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,

        scaffoldBackgroundColor: const Color(0xFF0B0F1A),

        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF7B61FF), // purple
          secondary: Color(0xFF00E5FF), // cyan
          tertiary: Color(0xFF64D2FF), // light blue

          surface: Color(0xFF12172A),
          onSurface: Colors.white,

          onPrimary: Colors.white,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B0F1A),
          foregroundColor: Colors.white,
          elevation: 0,
        ),

        cardTheme: const CardThemeData(
          color: Color(0xFF12172A),
          elevation: 6,
          shadowColor: Colors.black54,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
      ),

      home: const BottomNav(),
    );
  }
}
