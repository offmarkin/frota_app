import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/formatters.dart';
import '../../../core/validators.dart';
import '../../../data/repositories/manutencao_repository.dart';
import '../../../data/repositories/veiculo_repository.dart';
import '../../../models/enums.dart';
import '../../../models/manutencao.dart';
import '../../../viewmodels/form_viewmodels.dart';
import '../../widgets/campos.dart';
import '../../widgets/dialogs.dart';

class ManutencaoFormArgs {
  const ManutencaoFormArgs({this.manutencao, this.veiculoId});
  final Manutencao? manutencao;
  final int? veiculoId;
}

class ManutencaoFormScreen extends StatelessWidget {
  const ManutencaoFormScreen({super.key, this.args = const ManutencaoFormArgs()});
  final ManutencaoFormArgs args;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ManutencaoFormViewModel(
        context.read<ManutencaoRepository>(),
        context.read<VeiculoRepository>(),
      )..iniciar(),
      child: _ManutencaoForm(args: args),
    );
  }
}

class _ManutencaoForm extends StatefulWidget {
  const _ManutencaoForm({required this.args});
  final ManutencaoFormArgs args;

  @override
  State<_ManutencaoForm> createState() => _ManutencaoFormState();
}

class _ManutencaoFormState extends State<_ManutencaoForm> {
  final _formKey = GlobalKey<FormState>();
  Manutencao? get _m => widget.args.manutencao;

  late int? _veiculoId = _m?.veiculoId ?? widget.args.veiculoId;
  late TipoManutencao? _tipo = _m?.tipo ?? TipoManutencao.PREVENTIVA;
  late DateTime? _data = _m?.data ?? hoje();
  late final _servico = TextEditingController(text: _m?.servico);
  late final _descricao = TextEditingController(text: _m?.descricao);
  late final _km = TextEditingController(text: _m?.km.toString());
  late final _custo = TextEditingController(text: _m == null ? null : formatarNumero(_m!.custo));
  late final _oficina = TextEditingController(text: _m?.oficina);
  final _intervaloKm = TextEditingController();
  final _intervaloMeses = TextEditingController();

  @override
  void initState() {
    super.initState();
    // A API não devolve o intervalo, mas dá para deduzir pela próxima revisão.
    final m = _m;
    if (m != null) {
      if (m.proximaKm != null) _intervaloKm.text = (m.proximaKm! - m.km).toString();
      if (m.proximaData != null) {
        final meses = (m.proximaData!.year - m.data.year) * 12 + m.proximaData!.month - m.data.month;
        if (meses > 0) _intervaloMeses.text = meses.toString();
      }
    }
  }

  @override
  void dispose() {
    for (final c in [_servico, _descricao, _km, _custo, _oficina, _intervaloKm, _intervaloMeses]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    final req = ManutencaoRequest(
      veiculoId: _veiculoId!,
      tipo: _tipo!,
      servico: _servico.text.trim(),
      descricao: _descricao.text.trim(),
      data: _data!,
      km: parseInteiro(_km.text)!,
      custo: parseDecimal(_custo.text)!,
      oficina: _oficina.text.trim(),
      intervaloKm: parseInteiro(_intervaloKm.text),
      intervaloMeses: parseInteiro(_intervaloMeses.text),
    );
    final ok = await context.read<ManutencaoFormViewModel>().salvar(_m?.id, req);
    if (ok && mounted) {
      mostrarMensagem(context, _m == null ? 'Manutenção registrada' : 'Manutenção atualizada');
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ManutencaoFormViewModel>();
    return FormularioBase(
      titulo: _m == null ? 'Nova manutenção' : 'Editar manutenção',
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
          DropdownButtonFormField<TipoManutencao>(
            value: _tipo,
            decoration: const InputDecoration(labelText: 'Tipo', border: OutlineInputBorder()),
            items: [for (final t in TipoManutencao.values) DropdownMenuItem(value: t, child: Text(t.rotulo))],
            onChanged: (v) => setState(() => _tipo = v),
            validator: (v) => v == null ? 'Escolha o tipo' : null,
          ),
        ]),
        TextFormField(
          controller: _servico,
          decoration:
              const InputDecoration(labelText: 'Serviço', hintText: 'Ex.: Troca de óleo', border: OutlineInputBorder()),
          validator: Validadores.tamanhoMaximo(80, obrigatorio: true),
        ),
        TextFormField(
          controller: _descricao,
          decoration: const InputDecoration(labelText: 'Descrição (opcional)', border: OutlineInputBorder()),
          maxLines: 2,
          validator: Validadores.tamanhoMaximo(500),
        ),
        LinhaResponsiva(children: [
          CampoData(rotulo: 'Data', valor: _data, ultimaData: hoje(), onChanged: (d) => setState(() => _data = d)),
          TextFormField(
            controller: _km,
            decoration: const InputDecoration(labelText: 'Km', border: OutlineInputBorder(), suffixText: 'km'),
            keyboardType: TextInputType.number,
            validator: Validadores.inteiro(),
          ),
        ]),
        LinhaResponsiva(children: [
          TextFormField(
            controller: _custo,
            decoration: const InputDecoration(labelText: 'Custo', border: OutlineInputBorder(), prefixText: 'R\$ '),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: Validadores.decimal(),
          ),
          TextFormField(
            controller: _oficina,
            decoration: const InputDecoration(labelText: 'Oficina (opcional)', border: OutlineInputBorder()),
            validator: Validadores.tamanhoMaximo(120),
          ),
        ]),
        Text('Próxima revisão (gera alerta pelo que vier primeiro)', style: Theme.of(context).textTheme.titleSmall),
        LinhaResponsiva(children: [
          TextFormField(
            controller: _intervaloKm,
            decoration: const InputDecoration(
                labelText: 'Daqui a quantos km? (opcional)', border: OutlineInputBorder(), suffixText: 'km'),
            keyboardType: TextInputType.number,
            validator: Validadores.inteiro(obrigatorio: false, positivo: true),
          ),
          TextFormField(
            controller: _intervaloMeses,
            decoration: const InputDecoration(
                labelText: 'Daqui a quantos meses? (opcional)', border: OutlineInputBorder(), suffixText: 'meses'),
            keyboardType: TextInputType.number,
            validator:
                Validadores.inteiro(obrigatorio: false, positivo: true, max: 120, mensagemFaixa: 'Máximo 120 meses'),
          ),
        ]),
      ],
    );
  }
}
