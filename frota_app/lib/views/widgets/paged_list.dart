import 'package:flutter/material.dart';

import '../../viewmodels/paged_list_viewmodel.dart';
import 'estados.dart';
import 'visual.dart';

/// ListView dinâmica ligada a um [PagedListViewModel]: puxar para atualizar,
/// carrega a próxima página ao chegar no fim e mostra carregando/erro/vazio.
class PagedList<T> extends StatefulWidget {
  const PagedList({
    super.key,
    required this.viewModel,
    required this.itemBuilder,
    required this.textoVazio,
    this.iconeVazio = Icons.inbox_outlined,
    this.cabecalho,
  });

  final PagedListViewModel<T> viewModel;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String textoVazio;
  final IconData iconeVazio;
  final Widget? cabecalho;

  @override
  State<PagedList<T>> createState() => _PagedListState<T>();
}

class _PagedListState<T> extends State<PagedList<T>> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
        widget.viewModel.carregarMais();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        Widget corpo;
        if (vm.carregando && vm.itens.isEmpty) {
          corpo = const Carregando(key: ValueKey('carregando'));
        } else if (vm.erro != null && vm.itens.isEmpty) {
          corpo = ErroView(key: const ValueKey('erro'), mensagem: vm.erro!, onTentarNovamente: vm.carregar);
        } else if (vm.itens.isEmpty) {
          corpo = LayoutBuilder(
            key: const ValueKey('vazio'),
            builder: (context, c) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: c.maxHeight, child: VazioView(texto: widget.textoVazio, icone: widget.iconeVazio))
              ],
            ),
          );
        } else {
          final extra = vm.temMais ? 1 : 0;
          corpo = ListView.builder(
            key: const ValueKey('lista'),
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: vm.itens.length + extra,
            itemBuilder: (context, index) {
              if (index >= vm.itens.length) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: vm.carregandoMais
                        ? const CircularProgressIndicator()
                        : TextButton(onPressed: vm.carregarMais, child: const Text('Carregar mais')),
                  ),
                );
              }
              return widget.itemBuilder(context, vm.itens[index]);
            },
          );
        }
        return Column(
          children: [
            if (widget.cabecalho != null) widget.cabecalho!,
            if (vm.carregando && vm.itens.isNotEmpty) const LinearProgressIndicator(),
            Expanded(child: RefreshIndicator(onRefresh: vm.carregar, child: TransicaoSuave(child: corpo))),
          ],
        );
      },
    );
  }
}
