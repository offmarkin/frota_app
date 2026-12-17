import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/repositories/abastecimento_repository.dart';
import 'data/repositories/dashboard_repository.dart';
import 'data/repositories/documento_repository.dart';
import 'data/repositories/manutencao_repository.dart';
import 'data/repositories/motorista_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/veiculo_repository.dart';
import 'data/repositories/viagem_repository.dart';
import 'data/services/api_client.dart';
import 'data/services/servidor_local.dart';
import 'viewmodels/navigation_viewmodel.dart';
import 'viewmodels/settings_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Carrega as preferências salvas (URL da API e tema) antes de abrir o app.
  final settings = SettingsViewModel(SettingsRepository());
  await settings.carregar();

  // O ApiClient sempre lê a URL atual das configurações.
  final api = ApiClient(baseUrl: () => settings.baseUrl);

  // Na versão do PC, liga a API ao abrir o app e desliga ao fechar.
  final servidor = ServidorLocal(baseUrl: () => settings.baseUrl);

  runApp(
    MultiProvider(
      providers: [
        // Estado global
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: servidor),
        ChangeNotifierProvider(create: (_) => NavigationViewModel()),
        // Camada de dados (Service + Repositories)
        Provider.value(value: api),
        Provider(create: (_) => VeiculoRepository(api)),
        Provider(create: (_) => MotoristaRepository(api)),
        Provider(create: (_) => AbastecimentoRepository(api)),
        Provider(create: (_) => ManutencaoRepository(api)),
        Provider(create: (_) => DocumentoRepository(api)),
        Provider(create: (_) => DashboardRepository(api)),
        Provider(create: (_) => ViagemRepository(api)),
      ],
      child: const FrotaApp(),
    ),
  );
}
