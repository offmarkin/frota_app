import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/formatters.dart';
import '../../../core/validators.dart';
import '../../../data/repositories/viagem_repository.dart';
import '../../../models/viagem.dart';
import '../../../viewmodels/form_viewmodels.dart';
import '../../widgets/campos.dart';
import '../../widgets/dialogs.dart';

/// Registra a devolução de uma viagem em andamento.
class DevolucaoFormScreen extends StatelessWidget {
  const DevolucaoFormScreen({super.key, required this.viagem});
  final Viagem viagem;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => DevolucaoFormViewModel(context.read<ViagemRepository>()),
      child: _DevolucaoForm(viagem: viagem),
    );
  }
}

class _DevolucaoForm extends StatefulWidget {
  const _DevolucaoForm({required this.viagem});
  final Viagem viagem;

  @override
  State<_DevolucaoForm> createState() => _DevolucaoFormState();
}

class _DevolucaoFormState extends State<_DevolucaoForm> {
  final _formKey = GlobalKey<FormState>();
  DateTime? _dataHora; // null = agora
  final _km = TextEditingController();
  final _obs = TextEditingController();

  @override
  void initState() {
    super.initState();
    _km.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _km.dispose();
    _obs.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    final req =
        DevolucaoRequest(dataHoraDevolucao: _dataHora, kmFinal: parseInteiro(_km.text)!, observacao: _obs.text.trim());
    final ok = await context.read<DevolucaoFormViewModel>().salvar(widget.viagem.id, req);
    if (ok && mounted) {
      mostrarMensagem(context, 'Devolução registrada');
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DevolucaoFormViewModel>();
    final v = widget.viagem;
    final kmFinal = parseInteiro(_km.text);
    final rodados = kmFinal == null ? null : kmFinal - v.kmInicial;
    return FormularioBase(
      titulo: 'Devolver ${v.placa ?? 'veículo'}',
      formKey: _formKey,
      salvando: vm.salvando,
      erro: vm.erro,
      onSalvar: _salvar,
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.key),
            title: Text('${v.placa ?? '-'} ${v.veiculoModelo ?? ''} • ${v.motoristaNome ?? '-'}'),
            subtitle: Text('Retirado em ${formatarDataHora(v.dataHoraRetirada)} com ${formatarKm(v.kmInicial)}'
                '${v.destino == null ? '' : '\nDestino: ${v.destino}'}'),
          ),
        ),
        LinhaResponsiva(children: [
          CampoDataHora(
            rotulo: 'Data/hora da devolução',
            valor: _dataHora,
            primeiraData: DateTime(v.dataHoraRetirada.year, v.dataHoraRetirada.month, v.dataHoraRetirada.day),
            onChanged: (d) => setState(() => _dataHora = d),
            validator: (d) => (d != null && d.isBefore(v.dataHoraRetirada)) ? 'Não pode ser antes da retirada' : null,
          ),
          TextFormField(
            controller: _km,
            decoration: InputDecoration(
              labelText: 'Km final',
              border: const OutlineInputBorder(),
              suffixText: 'km',
              helperText: rodados != null && rodados >= 0
                  ? '${formatarKm(rodados)} rodados'
                  : 'Mínimo ${formatarKm(v.kmInicial)}',
            ),
            keyboardType: TextInputType.number,
            validator: (t) {
              final erro = Validadores.inteiro()(t);
              if (erro != null) return erro;
              if (parseInteiro(t)! < v.kmInicial) return 'Menor que o km inicial (${formatarKm(v.kmInicial)})';
              return null;
            },
          ),
        ]),
        TextFormField(
          controller: _obs,
          decoration: const InputDecoration(labelText: 'Observação (opcional)', border: OutlineInputBorder()),
          maxLines: 2,
          validator: Validadores.tamanhoMaximo(500),
        ),
      ],
    );
  }
}
