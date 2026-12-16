import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/navigation_viewmodel.dart';
import '../widgets/secao_scaffold.dart';
import '../widgets/visual.dart';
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

    if (!isDesktop(context)) return TransicaoSuave(child: tela);

    final extendido = MediaQuery.sizeOf(context).width >= 1100;
    final cores = Theme.of(context).colorScheme;
    return Scaffold(
      body: Row(children: [
        // Menu lateral "flutuante" de vidro fosco.
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 0, 12),
          child: Vidro(
            raio: 24,
            desfoque: 0,
            child: NavigationRail(
              extended: extendido,
              minExtendedWidth: 220,
              labelType: extendido ? NavigationRailLabelType.none : NavigationRailLabelType.all,
              selectedIndex: nav.atual.index,
              onDestinationSelected: (i) => nav.irPara(Secao.values[i]),
              leading: Padding(
                padding: const EdgeInsets.fromLTRB(4, 12, 4, 20),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        colors: [cores.primary, cores.tertiary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Icon(Icons.local_shipping_rounded, color: cores.onPrimary, size: 22),
                  ),
                  if (extendido) ...[
                    const SizedBox(width: 12),
                    Text('Frota', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  ],
                ]),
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
          ),
        ),
        // Troca de seção suave (fade + leve deslize).
        Expanded(
          child: TransicaoSuave(child: tela),
        ),
      ]),
    );
  }
}
