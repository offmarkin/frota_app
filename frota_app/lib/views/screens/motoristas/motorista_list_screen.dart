import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/motorista_repository.dart';
import '../../../models/motorista.dart';
import '../../../viewmodels/motorista_viewmodel.dart';
import '../../app_routes.dart';
import '../../widgets/chips.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/paged_list.dart';
import '../../widgets/secao_scaffold.dart';
import '../../widgets/visual.dart';
import '../documentos/documento_form_screen.dart';

class MotoristaListScreen extends StatelessWidget {
  const MotoristaListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => MotoristaListViewModel(context.read<MotoristaRepository>())..carregar(),
      child: Builder(builder: (context) {
        final vm = context.read<MotoristaListViewModel>();
        return SecaoScaffold(
          titulo: 'Motoristas',
          actions: [IconButton(onPressed: vm.carregar, icon: const Icon(Icons.refresh), tooltip: 'Atualizar')],
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              final salvou = await Navigator.pushNamed(context, AppRoutes.motoristaForm);
              if (salvou == true) vm.carregar();
            },
            icon: const Icon(Icons.person_add),
            label: const Text('Novo motorista'),
          ),
          body: PagedList<Motorista>(
            viewModel: vm,
            cabecalho: const _FiltroAtivo(),
            textoVazio: 'Nenhum motorista encontrado.',
            iconeVazio: Icons.badge_outlined,
            itemBuilder: (context, m) => _MotoristaTile(m),
          ),
        );
      }),
    );
  }
}

class _FiltroAtivo extends StatelessWidget {
  const _FiltroAtivo();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MotoristaListViewModel>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Wrap(spacing: 8, children: [
        ChoiceChip(label: const Text('Ativos'), selected: vm.ativo == true, onSelected: (_) => vm.filtrar(true)),
        ChoiceChip(label: const Text('Inativos'), selected: vm.ativo == false, onSelected: (_) => vm.filtrar(false)),
        ChoiceChip(label: const Text('Todos'), selected: vm.ativo == null, onSelected: (_) => vm.filtrar(null)),
      ]),
    );
  }
}

class _MotoristaTile extends StatelessWidget {
  const _MotoristaTile(this.m);
  final Motorista m;

  @override
  Widget build(BuildContext context) {
    final vm = context.read<MotoristaListViewModel>();
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: IconeSuave.letra(m.nome.isEmpty ? '?' : m.nome[0].toUpperCase(),
            cor: m.ativo ? null : Theme.of(context).colorScheme.outline),
        title: Text(m.nome),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (!m.ativo) Etiqueta('Inativo', cor: Colors.grey.shade600),
              Text('CPF ${m.cpf} • CNH ${m.cnhNumero} (${m.cnhCategoria?.rotulo ?? '-'})'),
              if (m.telefone != null) Text(m.telefone!),
              if (m.email != null) Text(m.email!),
            ],
          ),
        ),
        onTap: () => _editar(context, vm),
        trailing: PopupMenuButton<String>(
          onSelected: (acao) async {
            switch (acao) {
              case 'editar':
                await _editar(context, vm);
              case 'cnh':
                final salvou = await Navigator.pushNamed(context, AppRoutes.documentoForm,
                    arguments: DocumentoFormArgs(motoristaId: m.id));
                if (salvou == true && context.mounted) mostrarMensagem(context, 'CNH cadastrada');
              case 'inativar':
                final ok = await confirmar(context,
                    titulo: 'Inativar motorista', mensagem: 'Inativar ${m.nome}?', botao: 'Inativar');
                if (ok && context.mounted) {
                  final erro = await vm.inativar(m);
                  if (context.mounted) mostrarResultado(context, erro, 'Motorista inativado');
                }
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'editar', child: ListTile(leading: Icon(Icons.edit), title: Text('Editar'))),
            const PopupMenuItem(
                value: 'cnh', child: ListTile(leading: Icon(Icons.badge_outlined), title: Text('Cadastrar CNH'))),
            if (m.ativo)
              const PopupMenuItem(
                  value: 'inativar', child: ListTile(leading: Icon(Icons.block), title: Text('Inativar'))),
          ],
        ),
      ),
    );
  }

  Future<void> _editar(BuildContext context, MotoristaListViewModel vm) async {
    final salvou = await Navigator.pushNamed(context, AppRoutes.motoristaForm, arguments: m);
    if (salvou == true) vm.carregar();
  }
}
