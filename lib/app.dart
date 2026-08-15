import 'package:flutter/material.dart';
import 'common/widgets/splash_gate.dart';
import 'core/theme/app_theme.dart';

class TechMarketApp extends StatelessWidget {
  const TechMarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TechMarket',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      home: const SplashGate(),
    );
  }
}
