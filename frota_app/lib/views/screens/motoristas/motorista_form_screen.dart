import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/validators.dart';
import '../../../data/repositories/motorista_repository.dart';
import '../../../models/enums.dart';
import '../../../models/motorista.dart';
import '../../../viewmodels/form_viewmodels.dart';
import '../../widgets/campos.dart';
import '../../widgets/dialogs.dart';

class MotoristaFormScreen extends StatelessWidget {
  const MotoristaFormScreen({super.key, this.motorista});
  final Motorista? motorista;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => MotoristaFormViewModel(context.read<MotoristaRepository>()),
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
    final ok = await context.read<MotoristaFormViewModel>().salvar(widget.motorista?.id, req);
    if (ok && mounted) {
      mostrarMensagem(context, widget.motorista == null ? 'Motorista cadastrado' : 'Motorista atualizado');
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
        if (widget.motorista == null)
          const Text('Depois de cadastrar, registre a CNH em Documentos (tipo CNH): sem CNH válida a API '
              'bloqueia abastecimentos com esse motorista.'),
      ],
    );
  }
}
