import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/formatters.dart';
import '../../../core/validators.dart';
import '../../../data/repositories/motorista_repository.dart';
import '../../../data/repositories/veiculo_repository.dart';
import '../../../data/repositories/viagem_repository.dart';
import '../../../models/veiculo.dart';
import '../../../models/viagem.dart';
import '../../../viewmodels/form_viewmodels.dart';
import '../../widgets/campos.dart';
import '../../widgets/dialogs.dart';

/// Registra a retirada de um veículo por um motorista.
class RetiradaFormScreen extends StatelessWidget {
  const RetiradaFormScreen({super.key, this.veiculoId});
  final int? veiculoId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => RetiradaFormViewModel(
        context.read<ViagemRepository>(),
        context.read<VeiculoRepository>(),
        context.read<MotoristaRepository>(),
      )..iniciar(),
      child: _RetiradaForm(veiculoId: veiculoId),
    );
  }
}

class _RetiradaForm extends StatefulWidget {
  const _RetiradaForm({this.veiculoId});
  final int? veiculoId;

  @override
  State<_RetiradaForm> createState() => _RetiradaFormState();
}

class _RetiradaFormState extends State<_RetiradaForm> {
  final _formKey = GlobalKey<FormState>();
  late int? _veiculoId = widget.veiculoId;
  int? _motoristaId;
  DateTime? _dataHora; // null = agora
  final _km = TextEditingController();
  final _destino = TextEditingController();
  final _finalidade = TextEditingController();

  @override
  void dispose() {
    for (final c in [_km, _destino, _finalidade]) {
      c.dispose();
    }
    super.dispose();
  }

  Veiculo? _veiculo(List<Veiculo> lista) {
    for (final v in lista) {
      if (v.id == _veiculoId) return v;
    }
    return null;
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    final req = RetiradaRequest(
      veiculoId: _veiculoId!,
      motoristaId: _motoristaId!,
      dataHoraRetirada: _dataHora,
      kmInicial: parseInteiro(_km.text),
      destino: _destino.text.trim(),
      finalidade: _finalidade.text.trim(),
    );
    final ok = await context.read<RetiradaFormViewModel>().salvar(req);
    if (ok && mounted) {
      mostrarMensagem(context, 'Retirada registrada');
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RetiradaFormViewModel>();
    final disponiveis = vm.veiculosDisponiveis;
    final veiculo = _veiculo(disponiveis);
    return FormularioBase(
      titulo: 'Retirar veículo',
      formKey: _formKey,
      salvando: vm.salvando,
      erro: vm.erro ?? vm.erroOpcoes,
      onSalvar: _salvar,
      children: [
        if (vm.carregandoOpcoes) const LinearProgressIndicator(),
        const Text('A API recusa veículo já em uso, em manutenção ou inativo, motorista com CNH vencida '
            'e motorista que ainda não devolveu outro veículo.'),
        LinhaResponsiva(children: [
          DropdownButtonFormField<int>(
            value: disponiveis.any((v) => v.id == _veiculoId) ? _veiculoId : null,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Veículo', border: OutlineInputBorder()),
            items: [for (final v in disponiveis) DropdownMenuItem(value: v.id, child: Text(v.rotulo))],
            onChanged: (v) => setState(() => _veiculoId = v),
            validator: (v) => v == null ? 'Escolha o veículo' : null,
          ),
          DropdownButtonFormField<int>(
            value: _motoristaId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Motorista', border: OutlineInputBorder()),
            items: [for (final m in vm.motoristas) DropdownMenuItem(value: m.id, child: Text(m.nome))],
            onChanged: (v) => setState(() => _motoristaId = v),
            validator: (v) => v == null ? 'Escolha o motorista' : null,
          ),
        ]),
        LinhaResponsiva(children: [
          CampoDataHora(
              rotulo: 'Data/hora da retirada', valor: _dataHora, onChanged: (d) => setState(() => _dataHora = d)),
          TextFormField(
            controller: _km,
            decoration: InputDecoration(
              labelText: 'Km inicial (opcional)',
              border: const OutlineInputBorder(),
              suffixText: 'km',
              helperText:
                  veiculo == null ? 'Vazio = km atual do veículo' : 'Vazio = km atual (${formatarKm(veiculo.kmAtual)})',
            ),
            keyboardType: TextInputType.number,
            validator: (t) {
              final erro = Validadores.inteiro(obrigatorio: false)(t);
              if (erro != null) return erro;
              final km = parseInteiro(t);
              if (km != null && veiculo != null && km < veiculo.kmAtual) {
                return 'Menor que o km atual (${formatarKm(veiculo.kmAtual)})';
              }
              return null;
            },
          ),
        ]),
        LinhaResponsiva(children: [
          TextFormField(
            controller: _destino,
            decoration: const InputDecoration(labelText: 'Destino (opcional)', border: OutlineInputBorder()),
            validator: Validadores.tamanhoMaximo(120),
          ),
          TextFormField(
            controller: _finalidade,
            decoration: const InputDecoration(labelText: 'Finalidade (opcional)', border: OutlineInputBorder()),
            validator: Validadores.tamanhoMaximo(255),
          ),
        ]),
      ],
    );
  }
}
