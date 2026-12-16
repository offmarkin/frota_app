import 'package:flutter/material.dart';

Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String mensagem,
  String botao = 'Confirmar',
}) async {
  final resposta = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titulo),
      content: Text(mensagem),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(botao)),
      ],
    ),
  );
  return resposta ?? false;
}

void mostrarMensagem(BuildContext context, String texto, {bool erro = false}) {
  final cores = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(texto),
      backgroundColor: erro ? cores.error : null,
      behavior: SnackBarBehavior.floating,
      width: MediaQuery.sizeOf(context).width >= 840 ? 420 : null,
    ));
}

/// Mostra o resultado de uma ação do ViewModel (null = sucesso).
void mostrarResultado(BuildContext context, String? erro, String sucesso) {
  if (!context.mounted) return;
  mostrarMensagem(context, erro ?? sucesso, erro: erro != null);
}
