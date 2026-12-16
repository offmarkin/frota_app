import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/formatters.dart';
import '../../../data/repositories/viagem_repository.dart';
import '../../../models/viagem.dart';
import '../../../viewmodels/viagem_viewmodel.dart';
import '../../app_routes.dart';
import '../../widgets/chips.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/estados.dart';
import '../../widgets/paged_list.dart';
import '../../widgets/secao_scaffold.dart';
import '../../widgets/visual.dart';

/// Viagens: quem retirou cada veículo, quando e com quantos km, e quando devolveu.
class ViagemListScreen extends StatelessWidget {
  const ViagemListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // Abre mostrando os veículos que estão fora agora.
      create: (context) => ViagemListViewModel(context.read<ViagemRepository>())..filtrar(true),
      child: Builder(builder: (context) {
        final vm = context.read<ViagemListViewModel>();
        return SecaoScaffold(
          titulo: 'Viagens',
          actions: [IconButton(onPressed: vm.carregar, icon: const Icon(Icons.refresh), tooltip: 'Atualizar')],
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              final salvou = await Navigator.pushNamed(context, AppRoutes.retiradaForm);
              if (salvou == true) vm.carregar();
            },
            icon: const Icon(Icons.key),
            label: const Text('Retirar veículo'),
          ),
          body: const ViagemLista(cabecalho: FiltroViagens()),
        );
      }),
    );
  }
}

class FiltroViagens extends StatelessWidget {
  const FiltroViagens({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ViagemListViewModel>();
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Wrap(spacing: 8, children: [
          ChoiceChip(
              label: const Text('Em andamento'), selected: vm.emAndamento == true, onSelected: (_) => vm.filtrar(true)),
          ChoiceChip(
              label: const Text('Finalizadas'),
              selected: vm.emAndamento == false,
              onSelected: (_) => vm.filtrar(false)),
          ChoiceChip(label: const Text('Todas'), selected: vm.emAndamento == null, onSelected: (_) => vm.filtrar(null)),
        ]),
      ),
    );
  }
}

/// Lista de viagens (usa o ViewModel acima na árvore). No Windows mostra
/// uma tabela; no celular, cards.
class ViagemLista extends StatelessWidget {
  const ViagemLista({super.key, this.cabecalho, this.mostrarVeiculo = true});
  final Widget? cabecalho;
  final bool mostrarVeiculo;

  @override
  Widget build(BuildContext context) {
    final vm = context.read<ViagemListViewModel>();
    if (isDesktop(context)) return _TabelaViagens(vm: vm, cabecalho: cabecalho, mostrarVeiculo: mostrarVeiculo);
    return PagedList<Viagem>(
      viewModel: vm,
      cabecalho: cabecalho,
      textoVazio: 'Nenhuma viagem encontrada.',
      iconeVazio: Icons.alt_route_outlined,
      itemBuilder: (context, v) => _ViagemTile(v, mostrarVeiculo: mostrarVeiculo),
    );
  }
}

/// Ações comuns da viagem: devolver e cancelar.
Future<void> _devolver(BuildContext context, Viagem v) async {
  final vm = context.read<ViagemListViewModel>();
  final salvou = await Navigator.pushNamed(context, AppRoutes.devolucaoForm, arguments: v);
  if (salvou == true) vm.carregar();
}

Future<void> _cancelar(BuildContext context, Viagem v) async {
  final vm = context.read<ViagemListViewModel>();
  final ok = await confirmar(context,
      titulo: 'Cancelar retirada',
      mensagem: 'Cancelar a retirada de ${v.placa ?? 'veículo'} por ${v.motoristaNome ?? 'motorista'}? '
          'Use só para retiradas lançadas por engano.',
      botao: 'Cancelar retirada');
  if (!ok) return;
  final erro = await vm.cancelar(v);
  if (context.mounted) mostrarResultado(context, erro, 'Retirada cancelada');
}

class SituacaoViagemChip extends StatelessWidget {
  const SituacaoViagemChip(this.v, {super.key});
  final Viagem v;

  @override
  Widget build(BuildContext context) => v.emAndamento
      ? Etiqueta('Em uso · ${formatarDuracao(v.duracao)}', cor: Colors.orange.shade800, icone: Icons.directions_car)
      : Etiqueta('Devolvido', cor: Colors.green.shade700, icone: Icons.check_circle_outline);
}

class _ViagemTile extends StatelessWidget {
  const _ViagemTile(this.v, {required this.mostrarVeiculo});
  final Viagem v;
  final bool mostrarVeiculo;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: IconeSuave(v.emAndamento ? Icons.key_rounded : Icons.assignment_turned_in_outlined,
            cor: v.emAndamento ? Colors.orange.shade800 : null),
        title: Text([
          if (mostrarVeiculo) v.placa ?? '-',
          v.motoristaNome ?? '-',
        ].join('  •  ')),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SituacaoViagemChip(v),
            const SizedBox(height: 4),
            Text('Retirada: ${formatarDataHora(v.dataHoraRetirada)} • ${formatarKm(v.kmInicial)}'),
            if (!v.emAndamento)
              Text('Devolução: ${formatarDataHora(v.dataHoraDevolucao)} • ${formatarKm(v.kmFinal)}'
                  ' (${formatarKm(v.kmPercorridos)} rodados)'),
            if (v.destino != null || v.finalidade != null)
              Text([v.destino, v.finalidade].whereType<String>().join(' • ')),
            if (v.observacao != null) Text('Obs.: ${v.observacao}'),
          ]),
        ),
        isThreeLine: true,
        trailing: v.emAndamento
            ? PopupMenuButton<String>(
                onSelected: (acao) => acao == 'devolver' ? _devolver(context, v) : _cancelar(context, v),
                itemBuilder: (context) => const [
                  PopupMenuItem(
                      value: 'devolver',
                      child: ListTile(leading: Icon(Icons.assignment_return), title: Text('Registrar devolução'))),
                  PopupMenuItem(
                      value: 'cancelar',
                      child: ListTile(leading: Icon(Icons.cancel_outlined), title: Text('Cancelar'))),
                ],
              )
            : null,
        onTap: v.emAndamento ? () => _devolver(context, v) : null,
      ),
    );
  }
}

/// Tabela de viagens para telas largas (Windows).
class _TabelaViagens extends StatelessWidget {
  const _TabelaViagens({required this.vm, required this.cabecalho, required this.mostrarVeiculo});
  final ViagemListViewModel vm;
  final Widget? cabecalho;
  final bool mostrarVeiculo;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        Widget corpo;
        if (vm.carregando && vm.itens.isEmpty) {
          corpo = const Carregando(key: ValueKey('carregando'));
        } else if (vm.erro != null && vm.itens.isEmpty) {
          corpo = ErroView(key: const ValueKey('erro'), mensagem: vm.erro!, onTentarNovamente: vm.carregar);
        } else if (vm.itens.isEmpty) {
          corpo = const VazioView(
              key: ValueKey('vazio'), texto: 'Nenhuma viagem encontrada.', icone: Icons.alt_route_outlined);
        } else {
          corpo = SingleChildScrollView(
            key: const ValueKey('lista'),
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 88),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Card(
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 16,
                    dataRowMinHeight: 48,
                    dataRowMaxHeight: 64,
                    columns: [
                      if (mostrarVeiculo) const DataColumn(label: Text('Veículo')),
                      const DataColumn(label: Text('Motorista')),
                      const DataColumn(label: Text('Retirada / devolução')),
                      const DataColumn(label: Text('Km (início → fim)')),
                      const DataColumn(label: Text('Destino / finalidade')),
                      const DataColumn(label: Text('Situação')),
                      const DataColumn(label: Text('')),
                    ],
                    rows: [
                      for (final v in vm.itens)
                        DataRow(cells: [
                          if (mostrarVeiculo) DataCell(Text('${v.placa ?? '-'}\n${v.veiculoModelo ?? ''}')),
                          DataCell(Text(v.motoristaNome ?? '-')),
                          DataCell(Text('${formatarDataHora(v.dataHoraRetirada)}\n'
                              '${v.emAndamento ? 'não devolvido' : formatarDataHora(v.dataHoraDevolucao)}')),
                          DataCell(Text(v.emAndamento
                              ? '${formatarKm(v.kmInicial)} → ...'
                              : '${formatarKm(v.kmInicial)} → ${formatarKm(v.kmFinal)}\n${formatarKm(v.kmPercorridos)} rodados')),
                          DataCell(ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 180),
                            child: Text([v.destino, v.finalidade].whereType<String>().join(' • '),
                                maxLines: 2, overflow: TextOverflow.ellipsis),
                          )),
                          DataCell(SituacaoViagemChip(v)),
                          DataCell(v.emAndamento
                              ? Row(mainAxisSize: MainAxisSize.min, children: [
                                  TextButton(onPressed: () => _devolver(context, v), child: const Text('Devolver')),
                                  IconButton(
                                    tooltip: 'Cancelar retirada',
                                    onPressed: () => _cancelar(context, v),
                                    icon: const Icon(Icons.cancel_outlined),
                                  ),
                                ])
                              : const SizedBox.shrink()),
                        ]),
                    ],
                  ),
                ),
              ),
              if (vm.temMais)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Center(
                    child: vm.carregandoMais
                        ? const CircularProgressIndicator()
                        : TextButton(onPressed: vm.carregarMais, child: const Text('Carregar mais')),
                  ),
                ),
            ]),
          );
        }
        return Column(children: [
          if (cabecalho != null) cabecalho!,
          if (vm.carregando && vm.itens.isNotEmpty) const LinearProgressIndicator(),
          Expanded(child: RefreshIndicator(onRefresh: vm.carregar, child: TransicaoSuave(child: corpo))),
        ]);
      },
    );
  }
}
