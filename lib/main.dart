import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'screens/nota_form_screen.dart';

void main() {
  runApp(const NotaPenjualanApp());
}

class NotaPenjualanApp extends StatelessWidget {
  const NotaPenjualanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(centerTitle: false, elevation: 0),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
      home: const NotaFormScreen(),
    );
  }
}
