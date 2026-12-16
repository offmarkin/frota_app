import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/formatters.dart';
import '../../../data/repositories/veiculo_repository.dart';
import '../../../models/enums.dart';
import '../../../models/veiculo.dart';
import '../../../viewmodels/veiculo_viewmodel.dart';
import '../../app_routes.dart';
import '../../widgets/chips.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/paged_list.dart';
import '../../widgets/secao_scaffold.dart';
import '../../widgets/visual.dart';

class VeiculoListScreen extends StatelessWidget {
  const VeiculoListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // O ViewModel da lista vive enquanto a tela estiver aberta.
    return ChangeNotifierProvider(
      create: (context) => VeiculoListViewModel(context.read<VeiculoRepository>())..carregar(),
      child: const _VeiculoListView(),
    );
  }
}

class _VeiculoListView extends StatelessWidget {
  const _VeiculoListView();

  Future<void> _novo(BuildContext context) async {
    final vm = context.read<VeiculoListViewModel>();
    final salvou = await Navigator.pushNamed(context, AppRoutes.veiculoForm);
    if (salvou == true) vm.carregar();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<VeiculoListViewModel>();
    return SecaoScaffold(
      titulo: 'Veículos',
      actions: [IconButton(onPressed: vm.carregar, icon: const Icon(Icons.refresh), tooltip: 'Atualizar')],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _novo(context),
        icon: const Icon(Icons.add),
        label: const Text('Novo veículo'),
      ),
      body: PagedList<Veiculo>(
        viewModel: vm,
        textoVazio: 'Nenhum veículo encontrado.\nCadastre o primeiro no botão "Novo veículo".',
        iconeVazio: Icons.directions_car_outlined,
        cabecalho: const _FiltroStatus(),
        itemBuilder: (context, v) => VeiculoTile(veiculo: v),
      ),
    );
  }
}

class _FiltroStatus extends StatelessWidget {
  const _FiltroStatus();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VeiculoListViewModel>();
    return Align(
        alignment: Alignment.centerLeft,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(
            children: [
              ChoiceChip(label: const Text('Todos'), selected: vm.filtro == null, onSelected: (_) => vm.filtrar(null)),
              for (final s in StatusVeiculo.values) ...[
                const SizedBox(width: 8),
                ChoiceChip(label: Text(s.rotulo), selected: vm.filtro == s, onSelected: (_) => vm.filtrar(s)),
              ],
            ],
          ),
        ));
  }
}

class VeiculoTile extends StatelessWidget {
  const VeiculoTile({super.key, required this.veiculo});
  final Veiculo veiculo;

  @override
  Widget build(BuildContext context) {
    final vm = context.read<VeiculoListViewModel>();
    final v = veiculo;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: IconeSuave(
            v.combustivel == TipoCombustivel.ELETRICO ? Icons.ev_station_outlined : Icons.directions_car_outlined),
        title: Text('${v.placa}  •  ${v.descricao}'),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusVeiculoChip(v.status),
              Text('${v.ano} • ${v.combustivel?.rotulo ?? '-'} • ${formatarKm(v.kmAtual)}'),
            ],
          ),
        ),
        onTap: () async {
          await Navigator.pushNamed(context, AppRoutes.veiculoDetalhe, arguments: v);
          vm.carregar(); // o km/status pode ter mudado
        },
        trailing: PopupMenuButton<String>(
          tooltip: 'Ações',
          onSelected: (acao) async {
            switch (acao) {
              case 'editar':
                final salvou = await Navigator.pushNamed(context, AppRoutes.veiculoForm, arguments: v);
                if (salvou == true) vm.carregar();
              case 'inativar':
                final ok = await confirmar(context,
                    titulo: 'Inativar veículo',
                    mensagem: 'Inativar ${v.placa}? O histórico de custos é mantido.',
                    botao: 'Inativar');
                if (ok && context.mounted) {
                  final erro = await vm.inativar(v);
                  if (context.mounted) mostrarResultado(context, erro, 'Veículo inativado');
                }
              default:
                final status = StatusVeiculo.values.byName(acao);
                final erro = await vm.alterarStatus(v, status);
                if (context.mounted) mostrarResultado(context, erro, 'Status alterado para ${status.rotulo}');
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'editar', child: ListTile(leading: Icon(Icons.edit), title: Text('Editar'))),
            for (final s in StatusVeiculo.values)
              if (s != v.status && s != StatusVeiculo.INATIVO)
                PopupMenuItem(
                  value: s.name,
                  child: ListTile(leading: const Icon(Icons.swap_horiz), title: Text('Marcar como ${s.rotulo}')),
                ),
            if (v.status != StatusVeiculo.INATIVO)
              const PopupMenuItem(
                value: 'inativar',
                child: ListTile(leading: Icon(Icons.block), title: Text('Inativar')),
              ),
          ],
        ),
      ),
    );
  }
}
