import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/formatters.dart';
import '../../../data/repositories/manutencao_repository.dart';
import '../../../models/enums.dart';
import '../../../models/manutencao.dart';
import '../../../viewmodels/manutencao_viewmodel.dart';
import '../../app_routes.dart';
import '../../widgets/chips.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/estados.dart';
import '../../widgets/paged_list.dart';
import '../../widgets/secao_scaffold.dart';
import '../../widgets/visual.dart';

/// Manutenções com duas abas: Histórico e Alertas.
class ManutencaoListScreen extends StatelessWidget {
  const ManutencaoListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (context) => ManutencaoListViewModel(context.read<ManutencaoRepository>())..carregar()),
        ChangeNotifierProvider(
            create: (context) => AlertaManutencaoViewModel(context.read<ManutencaoRepository>())..carregar()),
      ],
      child: DefaultTabController(
        length: 2,
        child: Builder(builder: (context) {
          Future<void> recarregar() async {
            await Future.wait([
              context.read<ManutencaoListViewModel>().carregar(),
              context.read<AlertaManutencaoViewModel>().carregar(),
            ]);
          }

          return SecaoScaffold(
            titulo: 'Manutenções',
            actions: [IconButton(onPressed: recarregar, icon: const Icon(Icons.refresh), tooltip: 'Atualizar')],
            bottom: const BarraAbas(abas: [
              AbaCompacta(Icons.history, 'Histórico'),
              AbaCompacta(Icons.notifications_active_outlined, 'Alertas'),
            ]),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () async {
                final salvou = await Navigator.pushNamed(context, AppRoutes.manutencaoForm);
                if (salvou == true) recarregar();
              },
              icon: const Icon(Icons.add),
              label: const Text('Nova manutenção'),
            ),
            body: const TabBarView(children: [ManutencaoLista(), AlertasManutencaoView()]),
          );
        }),
      ),
    );
  }
}

/// Lista paginada de manutenções (usa o ViewModel acima na árvore).
class ManutencaoLista extends StatelessWidget {
  const ManutencaoLista({super.key, this.mostrarPlaca = true, this.aoAlterar});
  final bool mostrarPlaca;

  /// Chamado depois de editar/excluir (ex.: para recarregar os alertas).
  final VoidCallback? aoAlterar;

  @override
  Widget build(BuildContext context) {
    return PagedList<Manutencao>(
      viewModel: context.read<ManutencaoListViewModel>(),
      textoVazio: 'Nenhuma manutenção registrada.',
      iconeVazio: Icons.build_outlined,
      itemBuilder: (context, m) => _ManutencaoTile(m, mostrarPlaca: mostrarPlaca, aoAlterar: aoAlterar),
    );
  }
}

class _ManutencaoTile extends StatelessWidget {
  const _ManutencaoTile(this.m, {required this.mostrarPlaca, this.aoAlterar});
  final Manutencao m;
  final bool mostrarPlaca;
  final VoidCallback? aoAlterar;

  @override
  Widget build(BuildContext context) {
    final vm = context.read<ManutencaoListViewModel>();
    final proxima = [
      if (m.proximaKm != null) formatarKm(m.proximaKm),
      if (m.proximaData != null) formatarData(m.proximaData),
    ].join(' ou ');
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: IconeSuave(
          m.tipo == TipoManutencao.CORRETIVA ? Icons.car_crash_outlined : Icons.build_outlined,
          cor: m.tipo == TipoManutencao.PREVENTIVA ? Colors.blue.shade700 : Colors.deepOrange.shade700,
        ),
        title: Text([
          m.servico,
          if (mostrarPlaca && m.placa != null) m.placa!,
          formatarMoeda(m.custo),
        ].join('  •  ')),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (m.tipo != null)
                Etiqueta(m.tipo!.rotulo,
                    cor: m.tipo == TipoManutencao.PREVENTIVA ? Colors.blue.shade700 : Colors.deepOrange.shade700),
              Text('${formatarData(m.data)} • ${formatarKm(m.km)}'),
              if (m.oficina != null) Text(m.oficina!),
              if (proxima.isNotEmpty) Text('Próxima: $proxima'),
            ],
          ),
        ),
        isThreeLine: m.descricao != null,
        onTap: () => _editar(context, vm),
        trailing: PopupMenuButton<String>(
          onSelected: (acao) async {
            if (acao == 'editar') return _editar(context, vm);
            final ok = await confirmar(context,
                titulo: 'Excluir manutenção', mensagem: 'Excluir "${m.servico}"?', botao: 'Excluir');
            if (ok && context.mounted) {
              final erro = await vm.excluir(m);
              if (context.mounted) mostrarResultado(context, erro, 'Manutenção excluída');
              aoAlterar?.call();
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'editar', child: ListTile(leading: Icon(Icons.edit), title: Text('Editar'))),
            PopupMenuItem(
                value: 'excluir', child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Excluir'))),
          ],
        ),
      ),
    );
  }

  Future<void> _editar(BuildContext context, ManutencaoListViewModel vm) async {
    final salvou = await Navigator.pushNamed(context, AppRoutes.manutencaoForm, arguments: m);
    if (salvou == true) {
      vm.carregar();
      aoAlterar?.call();
    }
  }
}

class AlertasManutencaoView extends StatelessWidget {
  const AlertasManutencaoView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AlertaManutencaoViewModel>();
    final filtros = Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text('Avisar com antecedência de'),
        DropdownButton<int>(
          value: vm.antecedenciaKm,
          items: [
            for (final km in [500, 1000, 2000, 5000]) DropdownMenuItem(value: km, child: Text(formatarKm(km)))
          ],
          onChanged: (v) => vm.alterarAntecedencia(km: v),
        ),
        const Text('ou'),
        DropdownButton<int>(
          value: vm.antecedenciaDias,
          items: [
            for (final d in [7, 15, 30, 60, 90]) DropdownMenuItem(value: d, child: Text('$d dias'))
          ],
          onChanged: (v) => vm.alterarAntecedencia(dias: v),
        ),
      ],
    );

    Widget corpo;
    if (vm.carregando && vm.alertas.isEmpty) {
      corpo = const Carregando();
    } else if (vm.erro != null) {
      corpo = ErroView(mensagem: vm.erro!, onTentarNovamente: vm.carregar);
    } else if (vm.alertas.isEmpty) {
      corpo = const VazioView(
          texto:
              'Nenhuma manutenção vencida ou próxima.\nInforme intervalo em km/meses ao registrar uma manutenção para gerar alertas.',
          icone: Icons.verified_outlined);
    } else {
      corpo = ListView.builder(
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: vm.alertas.length,
        itemBuilder: (context, i) => AlertaTile(vm.alertas[i]),
      );
    }
    return Column(children: [
      Align(
        alignment: Alignment.centerLeft,
        child: Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: filtros),
      ),
      if (vm.carregando && vm.alertas.isNotEmpty) const LinearProgressIndicator(),
      Expanded(child: RefreshIndicator(onRefresh: vm.carregar, child: corpo)),
    ]);
  }
}

class AlertaTile extends StatelessWidget {
  const AlertaTile(this.a, {super.key});
  final AlertaManutencao a;

  @override
  Widget build(BuildContext context) {
    final restante = [
      if (a.kmRestantes != null)
        a.kmRestantes! < 0 ? '${formatarKm(-a.kmRestantes!)} atrasado' : 'faltam ${formatarKm(a.kmRestantes)}',
      if (a.diasRestantes != null)
        a.diasRestantes! < 0 ? '${-a.diasRestantes!} dias atrasado' : 'faltam ${a.diasRestantes} dias',
    ].join(' • ');
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: Icon(Icons.warning_amber_rounded, color: corSituacao(a.situacao), size: 32),
        title: Text('${a.servico}  •  ${a.placa ?? ''}'),
        subtitle: Text([
          if (restante.isNotEmpty) restante,
          if (a.proximaKm != null) 'Próxima em ${formatarKm(a.proximaKm)} (atual ${formatarKm(a.kmAtual)})',
          if (a.proximaData != null) 'Data limite ${formatarData(a.proximaData)}',
          if (a.motivo != null) a.motivo!,
        ].join('\n')),
        trailing: SituacaoChip(a.situacao),
      ),
    );
  }
}
