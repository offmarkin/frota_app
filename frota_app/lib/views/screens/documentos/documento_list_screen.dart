import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/formatters.dart';
import '../../../data/repositories/documento_repository.dart';
import '../../../models/documento.dart';
import '../../../models/enums.dart';
import '../../../viewmodels/documento_viewmodel.dart';
import '../../app_routes.dart';
import '../../widgets/chips.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/estados.dart';
import '../../widgets/paged_list.dart';
import '../../widgets/secao_scaffold.dart';
import '../../widgets/visual.dart';
import 'documento_form_screen.dart';

/// Documentos com duas abas: Todos e Vencimentos.
class DocumentoListScreen extends StatelessWidget {
  const DocumentoListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (context) => DocumentoListViewModel(context.read<DocumentoRepository>())..carregar()),
        ChangeNotifierProvider(
            create: (context) => VencimentoViewModel(context.read<DocumentoRepository>())..carregar()),
      ],
      child: DefaultTabController(
        length: 2,
        child: Builder(builder: (context) {
          Future<void> recarregar() async {
            await Future.wait([
              context.read<DocumentoListViewModel>().carregar(),
              context.read<VencimentoViewModel>().carregar(),
            ]);
          }

          return SecaoScaffold(
            titulo: 'Documentos',
            actions: [IconButton(onPressed: recarregar, icon: const Icon(Icons.refresh), tooltip: 'Atualizar')],
            bottom: const BarraAbas(abas: [
              AbaCompacta(Icons.folder_outlined, 'Todos'),
              AbaCompacta(Icons.event_busy_outlined, 'Vencimentos'),
            ]),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () async {
                final salvou = await Navigator.pushNamed(context, AppRoutes.documentoForm);
                if (salvou == true) recarregar();
              },
              icon: const Icon(Icons.add),
              label: const Text('Novo documento'),
            ),
            body: TabBarView(children: [
              DocumentoLista(cabecalho: const _FiltroTipo(), aoAlterar: recarregar),
              const _VencimentosView(),
            ]),
          );
        }),
      ),
    );
  }
}

class _FiltroTipo extends StatelessWidget {
  const _FiltroTipo();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DocumentoListViewModel>();
    return Align(
        alignment: Alignment.centerLeft,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(children: [
            ChoiceChip(label: const Text('Todos'), selected: vm.tipo == null, onSelected: (_) => vm.filtrar(null)),
            for (final t in TipoDocumento.values) ...[
              const SizedBox(width: 8),
              ChoiceChip(label: Text(t.rotulo), selected: vm.tipo == t, onSelected: (_) => vm.filtrar(t)),
            ],
          ]),
        ));
  }
}

/// Lista paginada de documentos (usa o ViewModel acima na árvore).
class DocumentoLista extends StatelessWidget {
  const DocumentoLista({super.key, this.cabecalho, this.aoAlterar});
  final Widget? cabecalho;
  final VoidCallback? aoAlterar;

  @override
  Widget build(BuildContext context) {
    final vm = context.read<DocumentoListViewModel>();
    return PagedList<Documento>(
      viewModel: vm,
      cabecalho: cabecalho,
      textoVazio: 'Nenhum documento cadastrado.',
      iconeVazio: Icons.description_outlined,
      itemBuilder: (context, d) => DocumentoTile(
        d,
        onEditar: () async {
          final salvou =
              await Navigator.pushNamed(context, AppRoutes.documentoForm, arguments: DocumentoFormArgs(documento: d));
          if (salvou == true) {
            vm.carregar();
            aoAlterar?.call();
          }
        },
        onExcluir: () async {
          final ok = await confirmar(context,
              titulo: 'Excluir documento',
              mensagem: 'Excluir ${d.tipo?.rotulo ?? 'documento'} de ${d.dono}?',
              botao: 'Excluir');
          if (ok && context.mounted) {
            final erro = await vm.excluir(d);
            if (context.mounted) mostrarResultado(context, erro, 'Documento excluído');
            aoAlterar?.call();
          }
        },
      ),
    );
  }
}

class DocumentoTile extends StatelessWidget {
  const DocumentoTile(this.d, {super.key, this.onEditar, this.onExcluir});
  final Documento d;
  final VoidCallback? onEditar;
  final VoidCallback? onExcluir;

  @override
  Widget build(BuildContext context) {
    final dias = d.diasParaVencer;
    final prazo = dias == null
        ? ''
        : dias < 0
            ? ' (venceu há ${-dias} dias)'
            : dias == 0
                ? ' (vence hoje)'
                : ' (faltam $dias dias)';
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: IconeSuave(d.tipo == TipoDocumento.CNH ? Icons.badge_outlined : Icons.description_outlined,
            cor: corSituacao(d.situacao)),
        title: Text('${d.tipo?.rotulo ?? 'Documento'}  •  ${d.dono}'),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SituacaoChip(d.situacao),
              Text('Vence em ${formatarData(d.dataVencimento)}$prazo'),
              if (d.numero != null) Text('Nº ${d.numero}'),
              if (d.valor != null) Text(formatarMoeda(d.valor)),
            ],
          ),
        ),
        onTap: onEditar,
        trailing: onExcluir == null
            ? null
            : IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Excluir', onPressed: onExcluir),
      ),
    );
  }
}

class _VencimentosView extends StatelessWidget {
  const _VencimentosView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VencimentoViewModel>();
    Widget corpo;
    if (vm.carregando && vm.documentos.isEmpty) {
      corpo = const Carregando();
    } else if (vm.erro != null) {
      corpo = ErroView(mensagem: vm.erro!, onTentarNovamente: vm.carregar);
    } else if (vm.documentos.isEmpty) {
      corpo = VazioView(
          texto: 'Nenhum documento vencido ou vencendo nos próximos ${vm.dias} dias.', icone: Icons.verified_outlined);
    } else {
      corpo = ListView.builder(
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: vm.documentos.length,
        itemBuilder: (context, i) => DocumentoTile(vm.documentos[i]),
      );
    }
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Row(children: [
          const Text('Vencidos ou vencendo em até'),
          const SizedBox(width: 12),
          DropdownButton<int>(
            value: vm.dias,
            items: [
              for (final d in [15, 30, 60, 90, 180, 365]) DropdownMenuItem(value: d, child: Text('$d dias'))
            ],
            onChanged: (v) => vm.alterarDias(v!),
          ),
        ]),
      ),
      if (vm.carregando && vm.documentos.isNotEmpty) const LinearProgressIndicator(),
      Expanded(child: RefreshIndicator(onRefresh: vm.carregar, child: corpo)),
    ]);
  }
}
