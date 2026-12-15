import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/formatters.dart';
import '../../../core/validators.dart';
import '../../../data/repositories/veiculo_repository.dart';
import '../../../models/enums.dart';
import '../../../models/veiculo.dart';
import '../../../viewmodels/form_viewmodels.dart';
import '../../widgets/campos.dart';
import '../../widgets/dialogs.dart';

/// Cadastro e edição de veículo. Recebe o veículo como argumento da rota
/// quando é edição.
class VeiculoFormScreen extends StatelessWidget {
  const VeiculoFormScreen({super.key, this.veiculo});
  final Veiculo? veiculo;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => VeiculoFormViewModel(context.read<VeiculoRepository>()),
      child: _VeiculoForm(veiculo: veiculo),
    );
  }
}

class _VeiculoForm extends StatefulWidget {
  const _VeiculoForm({this.veiculo});
  final Veiculo? veiculo;

  @override
  State<_VeiculoForm> createState() => _VeiculoFormState();
}

class _VeiculoFormState extends State<_VeiculoForm> {
  final _formKey = GlobalKey<FormState>();
  late final _placa = TextEditingController(text: widget.veiculo?.placa);
  late final _marca = TextEditingController(text: widget.veiculo?.marca);
  late final _modelo = TextEditingController(text: widget.veiculo?.modelo);
  late final _ano = TextEditingController(text: widget.veiculo?.ano.toString());
  late final _km = TextEditingController(text: widget.veiculo?.kmAtual.toString());
  late TipoCombustivel? _combustivel = widget.veiculo?.combustivel;

  @override
  void dispose() {
    for (final c in [_placa, _marca, _modelo, _ano, _km]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    final req = VeiculoRequest(
      placa: Validadores.normalizarPlaca(_placa.text),
      marca: _marca.text.trim(),
      modelo: _modelo.text.trim(),
      ano: parseInteiro(_ano.text)!,
      combustivel: _combustivel!,
      kmAtual: parseInteiro(_km.text)!,
    );
    final ok = await context.read<VeiculoFormViewModel>().salvar(widget.veiculo?.id, req);
    if (ok && mounted) {
      mostrarMensagem(context, widget.veiculo == null ? 'Veículo cadastrado' : 'Veículo atualizado');
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VeiculoFormViewModel>();
    return FormularioBase(
      titulo: widget.veiculo == null ? 'Novo veículo' : 'Editar ${widget.veiculo!.placa}',
      formKey: _formKey,
      salvando: vm.salvando,
      erro: vm.erro,
      onSalvar: _salvar,
      children: [
        LinhaResponsiva(children: [
          TextFormField(
            controller: _placa,
            decoration: const InputDecoration(
                labelText: 'Placa', hintText: 'ABC1D23 ou ABC-1234', border: OutlineInputBorder()),
            textCapitalization: TextCapitalization.characters,
            validator: Validadores.placa,
          ),
          DropdownButtonFormField<TipoCombustivel>(
            value: _combustivel,
            decoration: const InputDecoration(labelText: 'Combustível', border: OutlineInputBorder()),
            items: [for (final t in TipoCombustivel.values) DropdownMenuItem(value: t, child: Text(t.rotulo))],
            onChanged: (v) => setState(() => _combustivel = v),
            validator: (v) => v == null ? 'Escolha o combustível' : null,
          ),
        ]),
        LinhaResponsiva(children: [
          TextFormField(
            controller: _marca,
            decoration: const InputDecoration(labelText: 'Marca', border: OutlineInputBorder()),
            validator: Validadores.tamanhoMaximo(60, obrigatorio: true),
          ),
          TextFormField(
            controller: _modelo,
            decoration: const InputDecoration(labelText: 'Modelo', border: OutlineInputBorder()),
            validator: Validadores.tamanhoMaximo(60, obrigatorio: true),
          ),
        ]),
        LinhaResponsiva(children: [
          TextFormField(
            controller: _ano,
            decoration: const InputDecoration(labelText: 'Ano', border: OutlineInputBorder()),
            keyboardType: TextInputType.number,
            validator: Validadores.inteiro(min: 1950, max: 2100, mensagemFaixa: 'Ano inválido'),
          ),
          TextFormField(
            controller: _km,
            decoration: const InputDecoration(labelText: 'Km atual', border: OutlineInputBorder(), suffixText: 'km'),
            keyboardType: TextInputType.number,
            validator: Validadores.inteiro(),
          ),
        ]),
      ],
    );
  }
}
