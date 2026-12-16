import 'package:flutter/material.dart';

import 'visual.dart';

class Carregando extends StatelessWidget {
  const Carregando({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator(strokeWidth: 3, strokeCap: StrokeCap.round));
}

/// Mostra um erro da API com botão de tentar de novo.
class ErroView extends StatelessWidget {
  const ErroView({super.key, required this.mensagem, this.onTentarNovamente});
  final String mensagem;
  final VoidCallback? onTentarNovamente;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconeSuave(Icons.cloud_off_rounded, cor: cores.error, tamanho: 72),
              const SizedBox(height: 16),
              Text('Não foi possível carregar', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(mensagem, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  if (onTentarNovamente != null)
                    FilledButton.icon(
                      onPressed: onTentarNovamente,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tentar novamente'),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/configuracoes'),
                    icon: const Icon(Icons.settings),
                    label: const Text('Configurar API'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VazioView extends StatelessWidget {
  const VazioView({super.key, required this.texto, this.icone = Icons.inbox_outlined});
  final String texto;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconeSuave(icone, cor: Theme.of(context).colorScheme.outline, tamanho: 72),
            const SizedBox(height: 16),
            Text(texto,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    )),
          ],
        ),
      ),
    );
  }
}
