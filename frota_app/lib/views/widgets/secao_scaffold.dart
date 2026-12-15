import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/navigation_viewmodel.dart';

/// Largura a partir da qual o app usa o layout de desktop (NavigationRail).
const larguraDesktop = 840.0;

bool isDesktop(BuildContext context) => MediaQuery.sizeOf(context).width >= larguraDesktop;

/// Scaffold das seções principais. No celular inclui o Drawer (menu lateral);
/// no Windows o menu fica no NavigationRail da HomePage.
class SecaoScaffold extends StatelessWidget {
  const SecaoScaffold({
    super.key,
    required this.titulo,
    required this.body,
    this.actions,
    this.bottom,
    this.floatingActionButton,
  });

  final String titulo;
  final Widget body;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo), actions: actions, bottom: bottom),
      drawer: isDesktop(context) ? null : const AppDrawer(),
      body: body,
      floatingActionButton: floatingActionButton,
    );
  }
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationViewModel>();
    final cores = Theme.of(context).colorScheme;
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: cores.primaryContainer),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.local_shipping, size: 48, color: cores.onPrimaryContainer),
                const SizedBox(height: 8),
                Text('Controle de Frotas',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(color: cores.onPrimaryContainer)),
              ],
            ),
          ),
          for (final secao in Secao.values)
            ListTile(
              leading: Icon(nav.atual == secao ? secao.iconeSelecionado : secao.icone),
              title: Text(secao.titulo),
              selected: nav.atual == secao,
              onTap: () {
                Navigator.pop(context); // fecha o drawer
                context.read<NavigationViewModel>().irPara(secao);
              },
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Configurações'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/configuracoes');
            },
          ),
        ],
      ),
    );
  }
}
