import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'viewmodels/settings_viewmodel.dart';
import 'views/app_routes.dart';

class FrotaApp extends StatelessWidget {
  const FrotaApp({super.key});

  ThemeData _tema(Brightness brilho) => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00695C), brightness: brilho),
        inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
      );

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsViewModel>();
    return MaterialApp(
      title: 'Frota',
      debugShowCheckedModeBanner: false,
      theme: _tema(Brightness.light),
      darkTheme: _tema(Brightness.dark),
      themeMode: settings.themeMode,
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
