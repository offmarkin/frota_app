import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/tema.dart';
import 'viewmodels/settings_viewmodel.dart';
import 'views/app_routes.dart';
import 'views/screens/iniciando_servidor_screen.dart';

class FrotaApp extends StatelessWidget {
  const FrotaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsViewModel>();
    return MaterialApp(
      title: 'Frota',
      debugShowCheckedModeBanner: false,
      theme: TemaApp.criar(Brightness.light),
      darkTheme: TemaApp.criar(Brightness.dark),
      themeMode: settings.themeMode,
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      // No PC: mostra "Iniciando servidor…" até a API responder.
      builder: (context, child) => PortaoServidor(child: child!),
    );
  }
}
