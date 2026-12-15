import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/formatters.dart';
import '../../../core/validators.dart';
import '../../../data/repositories/abastecimento_repository.dart';
import '../../../data/repositories/motorista_repository.dart';
import '../../../data/repositories/veiculo_repository.dart';
import '../../../models/abastecimento.dart';
import '../../../models/enums.dart';
import '../../../models/veiculo.dart';
import '../../../viewmodels/form_viewmodels.dart';
import '../../widgets/campos.dart';
import '../../widgets/dialogs.dart';

class AbastecimentoFormScreen extends StatelessWidget {
  const AbastecimentoFormScreen({super.key, this.veiculoId});

  /// Veículo já escolhido (quando aberto pelo detalhe do veículo).
  final int? veiculoId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AbastecimentoFormViewModel(
        context.read<AbastecimentoRepository>(),
        context.read<VeiculoRepository>(),
        context.read<MotoristaRepository>(),
      )..iniciar(),
      child: _AbastecimentoForm(veiculoId: veiculoId),
    );
  }
}

class _AbastecimentoForm extends StatefulWidget {
  const _AbastecimentoForm({this.veiculoId});
  final int? veiculoId;

  @override
  State<_AbastecimentoForm> createState() => _AbastecimentoFormState();
}

class _AbastecimentoFormState extends State<_AbastecimentoForm> {
  final _formKey = GlobalKey<FormState>();
  late int? _veiculoId = widget.veiculoId;
  int? _motoristaId;
  DateTime? _data = hoje();
  TipoCombustivel? _combustivel;
  bool _tanqueCheio = true;
  final _km = TextEditingController();
  final _litros = TextEditingController();
  final _valor = TextEditingController();
  final _posto = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Atualiza o preço por litro calculado enquanto o usuário digita.
    _litros.addListener(() => setState(() {}));
    _valor.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final c in [_km, _litros, _valor, _posto]) {
      c.dispose();
    }
    super.dispose();
  }

  Veiculo? _veiculoSelecionado(List<Veiculo> veiculos) {
    for (final v in veiculos) {
      if (v.id == _veiculoId) return v;
    }
    return null;
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    final req = AbastecimentoRequest(
      veiculoId: _veiculoId!,
      motoristaId: _motoristaId,
      data: _data!,
      km: parseInteiro(_km.text)!,
      litros: parseDecimal(_litros.text)!,
      valorTotal: parseDecimal(_valor.text)!,
      combustivel: _combustivel,
      tanqueCheio: _tanqueCheio,
      posto: _posto.text.trim(),
    );
    final ok = await context.read<AbastecimentoFormViewModel>().salvar(req);
    if (ok && mounted) {
      mostrarMensagem(context, 'Abastecimento registrado');
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AbastecimentoFormViewModel>();
    final veiculo = _veiculoSelecionado(vm.veiculos);
    final litros = parseDecimal(_litros.text);
    final valor = parseDecimal(_valor.text);
    final precoLitro = (litros != null && litros > 0 && valor != null) ? valor / litros : null;

    return FormularioBase(
      titulo: 'Registrar abastecimento',
      formKey: _formKey,
      salvando: vm.salvando,
      erro: vm.erro ?? vm.erroOpcoes,
      onSalvar: _salvar,
      children: [
        if (vm.carregandoOpcoes) const LinearProgressIndicator(),
        LinhaResponsiva(children: [
          DropdownButtonFormField<int>(
            value: vm.veiculos.any((v) => v.id == _veiculoId) ? _veiculoId : null,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Veículo', border: OutlineInputBorder()),
            items: [for (final v in vm.veiculos) DropdownMenuItem(value: v.id, child: Text(v.rotulo))],
            onChanged: (v) => setState(() => _veiculoId = v),
            validator: (v) => v == null ? 'Escolha o veículo' : null,
          ),
          DropdownButtonFormField<int?>(
            value: _motoristaId,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Motorista (opcional)',
              border: OutlineInputBorder(),
              helperText: 'Se informado, a CNH precisa estar válida',
            ),
            items: [
              const DropdownMenuItem<int?>(value: null, child: Text('Nenhum')),
              for (final m in vm.motoristas) DropdownMenuItem<int?>(value: m.id, child: Text(m.nome)),
            ],
            onChanged: (v) => setState(() => _motoristaId = v),
          ),
        ]),
        LinhaResponsiva(children: [
          CampoData(
            rotulo: 'Data',
            valor: _data,
            ultimaData: hoje(),
            onChanged: (d) => setState(() => _data = d),
          ),
          TextFormField(
            controller: _km,
            decoration: InputDecoration(
              labelText: 'Km no hodômetro',
              border: const OutlineInputBorder(),
              suffixText: 'km',
              helperText: veiculo == null ? null : 'Atual: ${formatarKm(veiculo.kmAtual)} (precisa ser maior)',
            ),
            keyboardType: TextInputType.number,
            validator: Validadores.inteiro(positivo: true),
          ),
        ]),
        LinhaResponsiva(children: [
          TextFormField(
            controller: _litros,
            decoration: const InputDecoration(labelText: 'Litros', border: OutlineInputBorder(), suffixText: 'L'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: Validadores.decimal(positivo: true),
          ),
          TextFormField(
            controller: _valor,
            decoration: InputDecoration(
              labelText: 'Valor total',
              border: const OutlineInputBorder(),
              prefixText: 'R\$ ',
              helperText: precoLitro == null ? null : 'Preço por litro: ${formatarMoeda(precoLitro)}',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: Validadores.decimal(positivo: true),
          ),
        ]),
        LinhaResponsiva(children: [
          DropdownButtonFormField<TipoCombustivel?>(
            value: _combustivel,
            decoration: const InputDecoration(labelText: 'Combustível', border: OutlineInputBorder()),
            items: [
              DropdownMenuItem<TipoCombustivel?>(
                value: null,
                child: Text('Do veículo${veiculo?.combustivel == null ? '' : ' (${veiculo!.combustivel!.rotulo})'}'),
              ),
              for (final t in TipoCombustivel.values)
                DropdownMenuItem<TipoCombustivel?>(value: t, child: Text(t.rotulo)),
            ],
            onChanged: (v) => setState(() => _combustivel = v),
          ),
          TextFormField(
            controller: _posto,
            decoration: const InputDecoration(labelText: 'Posto (opcional)', border: OutlineInputBorder()),
            validator: Validadores.tamanhoMaximo(120),
          ),
        ]),
        SwitchListTile(
          value: _tanqueCheio,
          onChanged: (v) => setState(() => _tanqueCheio = v),
          title: const Text('Tanque cheio'),
          subtitle: const Text('Necessário para calcular o consumo (km/l) pelo método do tanque cheio'),
        ),
      ],
    );
  }
}
