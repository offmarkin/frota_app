import 'package:flutter/material.dart';

import '../models/manutencao.dart';
import '../models/motorista.dart';
import '../models/veiculo.dart';
import '../models/viagem.dart';
import 'screens/abastecimentos/abastecimento_form_screen.dart';
import 'screens/documentos/documento_form_screen.dart';
import 'screens/home_page.dart';
import 'screens/manutencoes/manutencao_form_screen.dart';
import 'screens/motoristas/motorista_form_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/veiculos/veiculo_detail_screen.dart';
import 'screens/veiculos/veiculo_form_screen.dart';
import 'screens/viagens/devolucao_form_screen.dart';
import 'screens/viagens/retirada_form_screen.dart';
import 'widgets/visual.dart';

/// Rotas nomeadas do app. Os argumentos são passados com
/// Navigator.pushNamed(context, rota, arguments: ...).
class AppRoutes {
  AppRoutes._();

  static const home = '/';
  static const configuracoes = '/configuracoes';
  static const veiculoForm = '/veiculos/form';
  static const veiculoDetalhe = '/veiculos/detalhe';
  static const motoristaForm = '/motoristas/form';
  static const abastecimentoForm = '/abastecimentos/form';
  static const manutencaoForm = '/manutencoes/form';
  static const documentoForm = '/documentos/form';
  static const retiradaForm = '/viagens/retirada';
  static const devolucaoForm = '/viagens/devolucao';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    final Widget tela = switch (settings.name) {
      home => const HomePage(),
      configuracoes => const SettingsScreen(),
      veiculoForm => VeiculoFormScreen(veiculo: args as Veiculo?),
      veiculoDetalhe => VeiculoDetailScreen(veiculo: args as Veiculo),
      motoristaForm => MotoristaFormScreen(motorista: args as Motorista?),
      abastecimentoForm => AbastecimentoFormScreen(veiculoId: args as int?),
      manutencaoForm => ManutencaoFormScreen(
          args: args is Manutencao
              ? ManutencaoFormArgs(manutencao: args)
              : (args as ManutencaoFormArgs?) ?? const ManutencaoFormArgs()),
      documentoForm => DocumentoFormScreen(args: (args as DocumentoFormArgs?) ?? const DocumentoFormArgs()),
      retiradaForm => RetiradaFormScreen(veiculoId: args as int?),
      devolucaoForm => DevolucaoFormScreen(viagem: args as Viagem),
      _ => const HomePage(),
    };
    // Cada tela ganha o fundo em degradê (as Scaffolds são transparentes).
    return MaterialPageRoute(builder: (_) => FundoApp(child: tela), settings: settings);
  }
}
