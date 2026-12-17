import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/services/servidor_local.dart';
import '../widgets/visual.dart';

/// Na versão do PC, segura o app numa tela "Iniciando servidor…" até a API
/// responder. No celular (ou com uma URL de outro computador) mostra o app direto.
///
/// Também encerra a API ao fechar a janela, se foi o app que a iniciou.
class PortaoServidor extends StatefulWidget {
  const PortaoServidor({super.key, required this.child});
  final Widget child;

  @override
  State<PortaoServidor> createState() => _PortaoServidorState();
}

class _PortaoServidorState extends State<PortaoServidor> {
  late final AppLifecycleListener _ciclo;
  bool _continuarSemServidor = false;

  late final ServidorLocal _servidor;

  @override
  void initState() {
    super.initState();
    _servidor = context.read<ServidorLocal>();
    _ciclo = AppLifecycleListener(onExitRequested: _aoFechar);
    WidgetsBinding.instance.addPostFrameCallback((_) => _servidor.iniciar());
  }

  Future<AppExitResponse> _aoFechar() async {
    await _servidor.encerrar();
    return AppExitResponse.exit;
  }

  @override
  void dispose() {
    _ciclo.dispose();
    unawaited(_servidor.encerrar());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final servidor = context.watch<ServidorLocal>();
    if (servidor.estado == EstadoServidor.pronto || _continuarSemServidor) return widget.child;

    return FundoApp(
      child: Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: servidor.estado == EstadoServidor.erro
                  ? _Erro(
                      mensagem: servidor.mensagem,
                      onTentarNovamente: servidor.iniciar,
                      onContinuar: () => setState(() => _continuarSemServidor = true),
                    )
                  : _Carregando(mensagem: servidor.mensagem),
            ),
          ),
        ),
      ),
    );
  }
}

class _Carregando extends StatelessWidget {
  const _Carregando({required this.mensagem});
  final String mensagem;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconeSuave(Icons.dns_rounded, cor: tema.colorScheme.primary, tamanho: 72),
        const SizedBox(height: 20),
        Text(mensagem.isEmpty ? 'Iniciando servidor…' : mensagem, style: tema.textTheme.titleMedium),
        const SizedBox(height: 6),
        Text('Isso leva alguns segundos na primeira vez.', style: tema.textTheme.bodySmall),
        const SizedBox(height: 24),
        const SizedBox(width: 220, child: LinearProgressIndicator()),
      ],
    );
  }
}

class _Erro extends StatelessWidget {
  const _Erro({required this.mensagem, required this.onTentarNovamente, required this.onContinuar});
  final String mensagem;
  final VoidCallback onTentarNovamente;
  final VoidCallback onContinuar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconeSuave(Icons.error_outline_rounded, cor: tema.colorScheme.error, tamanho: 72),
        const SizedBox(height: 16),
        Text('Não foi possível iniciar o servidor', style: tema.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(mensagem, textAlign: TextAlign.center, style: tema.textTheme.bodySmall),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            FilledButton.icon(
              onPressed: onTentarNovamente,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
            OutlinedButton.icon(
              onPressed: onContinuar,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Abrir mesmo assim'),
            ),
          ],
        ),
      ],
    );
  }
}
