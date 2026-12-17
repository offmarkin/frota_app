import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frota_app/app.dart';
import 'package:frota_app/data/repositories/abastecimento_repository.dart';
import 'package:frota_app/data/repositories/dashboard_repository.dart';
import 'package:frota_app/data/repositories/documento_repository.dart';
import 'package:frota_app/data/repositories/manutencao_repository.dart';
import 'package:frota_app/data/repositories/motorista_repository.dart';
import 'package:frota_app/data/repositories/settings_repository.dart';
import 'package:frota_app/data/repositories/veiculo_repository.dart';
import 'package:frota_app/data/repositories/viagem_repository.dart';
import 'package:frota_app/data/services/api_client.dart';
import 'package:frota_app/data/services/servidor_local.dart';
import 'package:frota_app/viewmodels/navigation_viewmodel.dart';
import 'package:frota_app/viewmodels/settings_viewmodel.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// API falsa com respostas no mesmo formato da Frota API.
http.Client apiFalsa() {
  final veiculo = {
    'id': 1,
    'placa': 'ABC1D23',
    'marca': 'Volkswagen',
    'modelo': 'Saveiro 1.6',
    'ano': 2022,
    'combustivel': 'FLEX',
    'kmAtual': 35550,
    'status': 'ATIVO',
  };
  final respostas = <String, Object>{
    '/api/v1/dashboard/resumo': {
      'veiculosAtivos': 1,
      'veiculosEmManutencao': 0,
      'motoristasAtivos': 1,
      'manutencoesVencidas': 0,
      'manutencoesProximas': 1,
      'documentosVencidos': 0,
      'documentosAVencer': 1,
    },
    '/api/v1/dashboard/custos': {
      'inicio': '2026-12-01',
      'fim': '2026-12-15',
      'custoTotalFrota': 788.75,
      'custoCombustivel': 468.75,
      'custoManutencao': 320.0,
      'custoDocumentos': 0,
      'veiculos': [
        {
          'veiculoId': 1,
          'placa': 'ABC1D23',
          'modelo': 'Volkswagen Saveiro 1.6',
          'custoCombustivel': 468.75,
          'custoManutencao': 320.0,
          'custoDocumentos': 0,
          'custoTotal': 788.75,
          'litros': 77.5,
          'kmRodados': 450,
          'consumoMedioKmL': 12.0,
          'custoPorKm': 1.75
        }
      ],
    },
    '/api/v1/manutencoes/alertas': [
      {
        'manutencaoId': 1,
        'veiculoId': 1,
        'placa': 'ABC1D23',
        'servico': 'Troca de óleo',
        'kmAtual': 35550,
        'proximaKm': 36000,
        'kmRestantes': 450,
        'proximaData': '2027-06-01',
        'diasRestantes': 168,
        'situacao': 'A_VENCER',
        'motivo': 'Faltam 450 km'
      }
    ],
    '/api/v1/documentos/vencimentos': {},
    '/api/v1/veiculos': {
      '_embedded': {
        'veiculos': [veiculo]
      },
      'page': {'number': 0, 'size': 20, 'totalElements': 1, 'totalPages': 1},
    },
    '/api/v1/viagens': {
      '_embedded': {
        'viagens': [
          {
            'id': 1,
            'veiculoId': 1,
            'placa': 'ABC1D23',
            'veiculoModelo': 'Volkswagen Saveiro 1.6',
            'motoristaId': 1,
            'motoristaNome': 'Maria Souza',
            'dataHoraRetirada': '2026-12-15T08:00:00',
            'kmInicial': 35550,
            'destino': 'Goiânia',
            'finalidade': 'Entrega',
            'situacao': 'EM_ANDAMENTO'
          },
          {
            'id': 2,
            'veiculoId': 1,
            'placa': 'ABC1D23',
            'veiculoModelo': 'Volkswagen Saveiro 1.6',
            'motoristaId': 1,
            'motoristaNome': 'João Lima',
            'dataHoraRetirada': '2026-12-10T07:30:00',
            'kmInicial': 35100,
            'dataHoraDevolucao': '2026-12-10T18:00:00',
            'kmFinal': 35550,
            'kmPercorridos': 450,
            'situacao': 'FINALIZADA'
          },
        ]
      },
      'page': {'number': 0, 'size': 20, 'totalElements': 2, 'totalPages': 1},
    },
    '/api/v1/motoristas': {
      'page': {'number': 0, 'size': 20, 'totalElements': 0, 'totalPages': 0}
    },
  };
  return MockClient((req) async {
    final corpo = respostas[req.url.path];
    if (corpo == null) return http.Response('{"title":"Não encontrado","detail":"x"}', 404);
    return http.Response.bytes(utf8.encode(jsonEncode(corpo)), 200, headers: {'content-type': 'application/hal+json'});
  });
}

Future<void> abrirApp(WidgetTester tester, Size tamanho) async {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final settings = SettingsViewModel(SettingsRepository());
  await settings.carregar();
  final api = ApiClient(baseUrl: () => 'http://teste/api/v1', client: apiFalsa());

  await tester.pumpWidget(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider(create: (_) => ServidorLocal(baseUrl: () => 'http://teste/api/v1')),
      ChangeNotifierProvider(create: (_) => NavigationViewModel()),
      Provider(create: (_) => VeiculoRepository(api)),
      Provider(create: (_) => MotoristaRepository(api)),
      Provider(create: (_) => AbastecimentoRepository(api)),
      Provider(create: (_) => ManutencaoRepository(api)),
      Provider(create: (_) => DocumentoRepository(api)),
      Provider(create: (_) => DashboardRepository(api)),
      Provider(create: (_) => ViagemRepository(api)),
    ],
    child: const FrotaApp(),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Windows (tela larga): menu fixo e painel com resumo', (tester) async {
    await abrirApp(tester, const Size(1280, 800));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Veículos ativos'), findsOneWidget);
    expect(find.textContaining('Troca de óleo'), findsWidgets);

    // Aba de custos
    await tester.tap(find.text('Custos'));
    await tester.pumpAndSettle();
    expect(find.text('R\$ 788,75'), findsWidgets);

    // Navega para veículos pelo menu
    await tester.tap(find.text('Veículos').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('ABC1D23'), findsOneWidget);
  });

  testWidgets('Celular (tela estreita): drawer e formulário com validação', (tester) async {
    await abrirApp(tester, const Size(400, 800));
    expect(find.byType(NavigationRail), findsNothing);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Veículos'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ABC1D23'), findsOneWidget);

    await tester.tap(find.text('Novo veículo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('A placa é obrigatória'), findsOneWidget);
    expect(find.text('Escolha o combustível'), findsOneWidget);
  });

  testWidgets('Celular: abas de manutenções e motoristas vazios', (tester) async {
    await abrirApp(tester, const Size(400, 800));
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Motoristas'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum motorista encontrado.'), findsOneWidget);
  });

  testWidgets('Viagens: tabela no Windows e cards no celular', (tester) async {
    await abrirApp(tester, const Size(1280, 800));
    expect(find.text('Em uso agora'), findsOneWidget);
    await tester.tap(find.text('Viagens').first);
    await tester.pumpAndSettle();
    expect(find.byType(DataTable), findsOneWidget);
    expect(find.text('Maria Souza'), findsOneWidget);
    expect(find.text('Devolver'), findsOneWidget);

    await tester.ensureVisible(find.text('Devolver'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Devolver'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Km final'), '35000');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Menor que o km inicial'), findsOneWidget);
  });

  testWidgets('Viagens no celular', (tester) async {
    await abrirApp(tester, const Size(400, 800));
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Viagens'));
    await tester.pumpAndSettle();
    expect(find.byType(DataTable), findsNothing);
    expect(find.textContaining('Maria Souza'), findsOneWidget);
    expect(find.textContaining('Em uso ·'), findsWidgets);
  });

  testWidgets('Novo motorista pede emissão e validade da CNH', (tester) async {
    await abrirApp(tester, const Size(1280, 900));
    await tester.tap(find.text('Motoristas').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Novo motorista'));
    await tester.pumpAndSettle();
    expect(find.text('Validade da CNH'), findsWidgets);
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Informe a data'), findsNWidgets(2));
  });
}
