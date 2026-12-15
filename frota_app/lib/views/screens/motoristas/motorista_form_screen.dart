import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/formatters.dart';
import '../../../core/validators.dart';
import '../../../data/repositories/documento_repository.dart';
import '../../../data/repositories/motorista_repository.dart';
import '../../../models/enums.dart';
import '../../../models/motorista.dart';
import '../../../viewmodels/form_viewmodels.dart';
import '../../widgets/campos.dart';
import '../../widgets/chips.dart';
import '../../widgets/dialogs.dart';

class MotoristaFormScreen extends StatelessWidget {
  const MotoristaFormScreen({super.key, this.motorista});
  final Motorista? motorista;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final vm = MotoristaFormViewModel(context.read<MotoristaRepository>(), context.read<DocumentoRepository>());
        if (motorista != null) vm.carregarCnh(motorista!.id);
        return vm;
      },
      child: _MotoristaForm(motorista: motorista),
    );
  }
}

class _MotoristaForm extends StatefulWidget {
  const _MotoristaForm({this.motorista});
  final Motorista? motorista;

  @override
  State<_MotoristaForm> createState() => _MotoristaFormState();
}

class _MotoristaFormState extends State<_MotoristaForm> {
  final _formKey = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.motorista?.nome);
  late final _cpf = TextEditingController(text: widget.motorista?.cpf);
  late final _cnh = TextEditingController(text: widget.motorista?.cnhNumero);
  late final _telefone = TextEditingController(text: widget.motorista?.telefone);
  late final _email = TextEditingController(text: widget.motorista?.email);
  late CategoriaCnh? _categoria = widget.motorista?.cnhCategoria;
  DateTime? _emissaoCnh;
  DateTime? _validadeCnh;
  bool get _novo => widget.motorista == null;

  @override
  void dispose() {
    for (final c in [_nome, _cpf, _cnh, _telefone, _email]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    final req = MotoristaRequest(
      nome: _nome.text.trim(),
      cpf: _cpf.text.trim(),
      cnhNumero: _cnh.text.trim(),
      cnhCategoria: _categoria!,
      telefone: _telefone.text.trim(),
      email: _email.text.trim(),
    );
    final ok = await context
        .read<MotoristaFormViewModel>()
        .salvar(widget.motorista?.id, req, emissaoCnh: _emissaoCnh, validadeCnh: _validadeCnh);
    if (ok && mounted) {
      final comCnh = _validadeCnh != null ? ' com a CNH' : '';
      mostrarMensagem(context, _novo ? 'Motorista cadastrado$comCnh' : 'Motorista atualizado$comCnh');
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MotoristaFormViewModel>();
    return FormularioBase(
      titulo: widget.motorista == null ? 'Novo motorista' : 'Editar motorista',
      formKey: _formKey,
      salvando: vm.salvando,
      erro: vm.erro,
      onSalvar: _salvar,
      children: [
        TextFormField(
          controller: _nome,
          decoration: const InputDecoration(labelText: 'Nome', border: OutlineInputBorder()),
          textCapitalization: TextCapitalization.words,
          validator: Validadores.tamanhoMaximo(120, obrigatorio: true),
        ),
        LinhaResponsiva(children: [
          TextFormField(
            controller: _cpf,
            decoration:
                const InputDecoration(labelText: 'CPF', hintText: '000.000.000-00', border: OutlineInputBorder()),
            keyboardType: TextInputType.number,
            validator: Validadores.cpf,
          ),
          TextFormField(
            controller: _cnh,
            decoration:
                const InputDecoration(labelText: 'Nº da CNH', hintText: '11 dígitos', border: OutlineInputBorder()),
            keyboardType: TextInputType.number,
            maxLength: 11,
            validator: Validadores.cnh,
          ),
        ]),
        DropdownButtonFormField<CategoriaCnh>(
          value: _categoria,
          decoration: const InputDecoration(labelText: 'Categoria da CNH', border: OutlineInputBorder()),
          items: [for (final c in CategoriaCnh.values) DropdownMenuItem(value: c, child: Text(c.rotulo))],
          onChanged: (v) => setState(() => _categoria = v),
          validator: (v) => v == null ? 'Escolha a categoria' : null,
        ),
        LinhaResponsiva(children: [
          TextFormField(
            controller: _telefone,
            decoration: const InputDecoration(
                labelText: 'Telefone (opcional)', hintText: '(64) 99999-0000', border: OutlineInputBorder()),
            keyboardType: TextInputType.phone,
            validator: Validadores.tamanhoMaximo(20),
          ),
          TextFormField(
            controller: _email,
            decoration: const InputDecoration(labelText: 'E-mail (opcional)', border: OutlineInputBorder()),
            keyboardType: TextInputType.emailAddress,
            validator: Validadores.email,
          ),
        ]),
        const Divider(),
        Text(_novo ? 'Validade da CNH' : 'CNH em Documentos', style: Theme.of(context).textTheme.titleSmall),
        if (!_novo) _CnhAtual(vm: vm),
        Text(_novo
            ? 'A CNH é cadastrada em Documentos junto com o motorista. Sem ela válida, a API bloqueia '
                'abastecimentos e retiradas com esse motorista.'
            : 'Para renovar, informe as datas da nova CNH (opcional). O documento antigo fica no histórico.'),
        LinhaResponsiva(children: [
          CampoData(
            rotulo: _novo ? 'Emissão da CNH' : 'Emissão da nova CNH (opcional)',
            valor: _emissaoCnh,
            obrigatorio: _novo,
            ultimaData: hoje(),
            onChanged: (d) => setState(() => _emissaoCnh = d),
            validator: (d) => (!_novo && d == null && _validadeCnh != null) ? 'Informe a emissão' : null,
          ),
          CampoData(
            rotulo: _novo ? 'Validade da CNH' : 'Validade da nova CNH (opcional)',
            valor: _validadeCnh,
            obrigatorio: _novo,
            onChanged: (d) => setState(() => _validadeCnh = d),
            validator: (d) {
              if (!_novo && d == null && _emissaoCnh != null) return 'Informe a validade';
              if (d != null && _emissaoCnh != null && !d.isAfter(_emissaoCnh!)) return 'Deve ser depois da emissão';
              return null;
            },
          ),
        ]),
      ],
    );
  }
}

class _CnhAtual extends StatelessWidget {
  const _CnhAtual({required this.vm});
  final MotoristaFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    if (vm.carregandoCnh) return const LinearProgressIndicator();
    final cnh = vm.cnhAtual;
    if (cnh == null) {
      return Etiqueta('Nenhuma CNH cadastrada em Documentos', cor: Colors.red.shade700, icone: Icons.error_outline);
    }
    return Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
      SituacaoChip(cnh.situacao),
      Text('Vence em ${formatarData(cnh.dataVencimento)}'),
    ]);
  }
}
