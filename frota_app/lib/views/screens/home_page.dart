import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/navigation_viewmodel.dart';
import '../widgets/secao_scaffold.dart';
import 'abastecimentos/abastecimento_list_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'documentos/documento_list_screen.dart';
import 'manutencoes/manutencao_list_screen.dart';
import 'motoristas/motorista_list_screen.dart';
import 'veiculos/veiculo_list_screen.dart';
import 'viagens/viagem_list_screen.dart';

/// Tela principal responsiva:
/// - Windows/tablet (largura >= 840): menu fixo à esquerda (NavigationRail);
/// - Celular: menu lateral (Drawer) aberto pelo ícone da AppBar.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Widget _tela(Secao secao) => switch (secao) {
        Secao.painel => const DashboardScreen(),
        Secao.veiculos => const VeiculoListScreen(),
        Secao.motoristas => const MotoristaListScreen(),
        Secao.viagens => const ViagemListScreen(),
        Secao.abastecimentos => const AbastecimentoListScreen(),
        Secao.manutencoes => const ManutencaoListScreen(),
        Secao.documentos => const DocumentoListScreen(),
      };

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationViewModel>();
    // A key faz a tela ser recriada ao trocar de seção, recarregando os dados.
    final tela = KeyedSubtree(key: ValueKey(nav.atual), child: _tela(nav.atual));

    if (!isDesktop(context)) return tela;

    final extendido = MediaQuery.sizeOf(context).width >= 1100;
    return Scaffold(
      body: Row(children: [
        NavigationRail(
          extended: extendido,
          labelType: extendido ? NavigationRailLabelType.none : NavigationRailLabelType.all,
          selectedIndex: nav.atual.index,
          onDestinationSelected: (i) => nav.irPara(Secao.values[i]),
          leading: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Icon(Icons.local_shipping, size: 36, color: Theme.of(context).colorScheme.primary),
          ),
          trailing: Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: IconButton(
                  tooltip: 'Configurações',
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => Navigator.pushNamed(context, '/configuracoes'),
                ),
              ),
            ),
          ),
          destinations: [
            for (final s in Secao.values)
              NavigationRailDestination(
                icon: Icon(s.icone),
                selectedIcon: Icon(s.iconeSelecionado),
                label: Text(s.titulo),
              ),
          ],
        ),
        const VerticalDivider(width: 1),
        Expanded(child: tela),
      ]),
    );
  }
}
