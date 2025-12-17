import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/home/presentation/home_page.dart';

void main() {
  runApp(const ProviderScope(child: LaboFisicaApp()));
}

class LaboFisicaApp extends StatelessWidget {
  const LaboFisicaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Labo Física 1",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}