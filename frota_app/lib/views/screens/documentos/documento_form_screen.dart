import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/formatters.dart';
import '../../../core/validators.dart';
import '../../../data/repositories/documento_repository.dart';
import '../../../data/repositories/motorista_repository.dart';
import '../../../data/repositories/veiculo_repository.dart';
import '../../../models/documento.dart';
import '../../../models/enums.dart';
import '../../../viewmodels/form_viewmodels.dart';
import '../../widgets/campos.dart';
import '../../widgets/dialogs.dart';

class DocumentoFormArgs {
  const DocumentoFormArgs({this.documento, this.veiculoId, this.motoristaId});
  final Documento? documento;
  final int? veiculoId;
  final int? motoristaId;
}

class DocumentoFormScreen extends StatelessWidget {
  const DocumentoFormScreen({super.key, this.args = const DocumentoFormArgs()});
  final DocumentoFormArgs args;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => DocumentoFormViewModel(
        context.read<DocumentoRepository>(),
        context.read<VeiculoRepository>(),
        context.read<MotoristaRepository>(),
      )..iniciar(),
      child: _DocumentoForm(args: args),
    );
  }
}

class _DocumentoForm extends StatefulWidget {
  const _DocumentoForm({required this.args});
  final DocumentoFormArgs args;

  @override
  State<_DocumentoForm> createState() => _DocumentoFormState();
}

class _DocumentoFormState extends State<_DocumentoForm> {
  final _formKey = GlobalKey<FormState>();
  Documento? get _d => widget.args.documento;

  late TipoDocumento? _tipo = _d?.tipo ??
      (widget.args.motoristaId != null
          ? TipoDocumento.CNH
          : (widget.args.veiculoId != null ? TipoDocumento.LICENCIAMENTO : null));
  late int? _veiculoId = _d?.veiculoId ?? widget.args.veiculoId;
  late int? _motoristaId = _d?.motoristaId ?? widget.args.motoristaId;
  late DateTime? _emissao = _d?.dataEmissao;
  late DateTime? _vencimento = _d?.dataVencimento;
  late final _numero = TextEditingController(text: _d?.numero);
  late final _valor = TextEditingController(text: _d?.valor == null ? null : formatarNumero(_d!.valor));
  late final _observacao = TextEditingController(text: _d?.observacao);

  @override
  void dispose() {
    for (final c in [_numero, _valor, _observacao]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    final doMotorista = _tipo!.doMotorista;
    final req = DocumentoRequest(
      tipo: _tipo!,
      numero: _numero.text.trim(),
      dataEmissao: _emissao!,
      dataVencimento: _vencimento!,
      valor: parseDecimal(_valor.text),
      veiculoId: doMotorista ? null : _veiculoId,
      motoristaId: doMotorista ? _motoristaId : null,
      observacao: _observacao.text.trim(),
    );
    final ok = await context.read<DocumentoFormViewModel>().salvar(_d?.id, req);
    if (ok && mounted) {
      mostrarMensagem(context, _d == null ? 'Documento cadastrado' : 'Documento atualizado');
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DocumentoFormViewModel>();
    final doMotorista = _tipo?.doMotorista ?? false;
    return FormularioBase(
      titulo: _d == null ? 'Novo documento' : 'Editar documento',
      formKey: _formKey,
      salvando: vm.salvando,
      erro: vm.erro ?? vm.erroOpcoes,
      onSalvar: _salvar,
      children: [
        if (vm.carregandoOpcoes) const LinearProgressIndicator(),
        if (_d == null)
          const Text('Para renovar um documento, cadastre um novo: o antigo fica no histórico e para de gerar alerta.'),
        LinhaResponsiva(children: [
          DropdownButtonFormField<TipoDocumento>(
            value: _tipo,
            decoration: const InputDecoration(labelText: 'Tipo', border: OutlineInputBorder()),
            items: [for (final t in TipoDocumento.values) DropdownMenuItem(value: t, child: Text(t.rotulo))],
            onChanged: (v) => setState(() => _tipo = v),
            validator: (v) => v == null ? 'Escolha o tipo' : null,
          ),
          if (doMotorista)
            DropdownButtonFormField<int>(
              key: const ValueKey('motorista'),
              value: vm.motoristas.any((m) => m.id == _motoristaId) ? _motoristaId : null,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Motorista', border: OutlineInputBorder()),
              items: [for (final m in vm.motoristas) DropdownMenuItem(value: m.id, child: Text(m.nome))],
              onChanged: (v) => setState(() => _motoristaId = v),
              validator: (v) => v == null ? 'A CNH precisa de um motorista' : null,
            )
          else
            DropdownButtonFormField<int>(
              key: const ValueKey('veiculo'),
              value: vm.veiculos.any((v) => v.id == _veiculoId) ? _veiculoId : null,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Veículo', border: OutlineInputBorder()),
              items: [for (final v in vm.veiculos) DropdownMenuItem(value: v.id, child: Text(v.rotulo))],
              onChanged: (v) => setState(() => _veiculoId = v),
              validator: (v) => v == null ? 'Escolha o veículo' : null,
            ),
        ]),
        LinhaResponsiva(children: [
          TextFormField(
            controller: _numero,
            decoration: const InputDecoration(labelText: 'Número (opcional)', border: OutlineInputBorder()),
            validator: Validadores.tamanhoMaximo(60),
          ),
          TextFormField(
            controller: _valor,
            decoration:
                const InputDecoration(labelText: 'Valor (opcional)', border: OutlineInputBorder(), prefixText: 'R\$ '),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: Validadores.decimal(obrigatorio: false),
          ),
        ]),
        LinhaResponsiva(children: [
          CampoData(rotulo: 'Data de emissão', valor: _emissao, onChanged: (d) => setState(() => _emissao = d)),
          CampoData(
            rotulo: 'Data de vencimento',
            valor: _vencimento,
            onChanged: (d) => setState(() => _vencimento = d),
            validator: (d) =>
                (d != null && _emissao != null && !d.isAfter(_emissao!)) ? 'Deve ser depois da emissão' : null,
          ),
        ]),
        TextFormField(
          controller: _observacao,
          decoration: const InputDecoration(labelText: 'Observação (opcional)', border: OutlineInputBorder()),
          maxLines: 2,
          validator: Validadores.tamanhoMaximo(500),
        ),
      ],
    );
  }
}
