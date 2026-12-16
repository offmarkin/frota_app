import 'package:flutter/material.dart';

import '../../models/enums.dart';

class Etiqueta extends StatelessWidget {
  const Etiqueta(this.texto, {super.key, required this.cor, this.icone});
  final String texto;
  final Color cor;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.22 : 0.11),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icone != null) ...[Icon(icone, size: 14, color: cor), const SizedBox(width: 5)],
          Flexible(
            child: Text(texto,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: cor, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class StatusVeiculoChip extends StatelessWidget {
  const StatusVeiculoChip(this.status, {super.key});
  final StatusVeiculo status;

  @override
  Widget build(BuildContext context) {
    final cor = switch (status) {
      StatusVeiculo.ATIVO => Colors.green.shade700,
      StatusVeiculo.EM_MANUTENCAO => Colors.orange.shade800,
      StatusVeiculo.INATIVO => Colors.grey.shade600,
    };
    return Etiqueta(status.rotulo, cor: cor);
  }
}

Color corSituacao(SituacaoVencimento? s) => switch (s) {
      SituacaoVencimento.VENCIDO => Colors.red.shade700,
      SituacaoVencimento.A_VENCER => Colors.orange.shade800,
      _ => Colors.green.shade700,
    };

class SituacaoChip extends StatelessWidget {
  const SituacaoChip(this.situacao, {super.key});
  final SituacaoVencimento? situacao;

  @override
  Widget build(BuildContext context) {
    final icone = switch (situacao) {
      SituacaoVencimento.VENCIDO => Icons.error_outline,
      SituacaoVencimento.A_VENCER => Icons.schedule,
      _ => Icons.check_circle_outline,
    };
    return Etiqueta(situacao?.rotulo ?? '-', cor: corSituacao(situacao), icone: icone);
  }
}
