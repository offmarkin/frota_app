import 'dart:ui';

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
      // Vidro fosco: desfoca a tela que fica atrás do menu.
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        // Material próprio para o destaque do item não ficar desfocado.
        child: Material(
          type: MaterialType.transparency,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 28, 12, 20),
                  child: Row(children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: LinearGradient(
                          colors: [cores.primary, cores.tertiary],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Icon(Icons.local_shipping_rounded, color: cores.onPrimary),
                    ),
                    const SizedBox(width: 14),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Frota',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                      Text('Controle de frotas', style: Theme.of(context).textTheme.bodySmall),
                    ]),
                  ]),
                ),
              ),
              for (final secao in Secao.values)
                ListTile(
                  leading: Icon(nav.atual == secao ? secao.iconeSelecionado : secao.icone),
                  title: Text(secao.titulo),
                  selected: nav.atual == secao,
                  selectedTileColor: cores.primary.withValues(alpha: 0.12),
                  onTap: () {
                    Navigator.pop(context); // fecha o drawer
                    context.read<NavigationViewModel>().irPara(secao);
                  },
                ),
              const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider()),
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
        ),
      ),
    );
  }
}
