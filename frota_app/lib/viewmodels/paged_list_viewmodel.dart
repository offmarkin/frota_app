import 'package:flutter/foundation.dart';

import '../data/services/api_client.dart';
import '../models/page_result.dart';

/// Base dos ViewModels de listagem: carrega a primeira página, busca as
/// próximas quando o usuário chega ao fim da lista (ListView dinâmica) e
/// guarda o estado de carregamento/erro para a View.
abstract class PagedListViewModel<T> extends ChangeNotifier {
  final List<T> _itens = [];
  List<T> get itens => List.unmodifiable(_itens);

  bool _carregando = false;
  bool get carregando => _carregando;

  bool _carregandoMais = false;
  bool get carregandoMais => _carregandoMais;

  String? _erro;
  String? get erro => _erro;

  int _pagina = 0;
  bool _temMais = true;
  bool get temMais => _temMais;

  int _total = 0;
  int get total => _total;

  bool _descartado = false;

  /// Cada ViewModel diz como buscar uma página no seu repository.
  @protected
  Future<PageResult<T>> buscarPagina(int pagina);

  Future<void> carregar() async {
    _carregando = true;
    _erro = null;
    _avisar();
    try {
      final resultado = await buscarPagina(0);
      _itens
        ..clear()
        ..addAll(resultado.itens);
      _pagina = 0;
      _temMais = !resultado.ultima;
      _total = resultado.totalElementos;
    } on ApiException catch (e) {
      _erro = e.descricao;
    } catch (e) {
      _erro = 'Erro inesperado: $e';
    } finally {
      _carregando = false;
      _avisar();
    }
  }

  Future<void> carregarMais() async {
    if (_carregando || _carregandoMais || !_temMais) return;
    _carregandoMais = true;
    _avisar();
    try {
      final resultado = await buscarPagina(_pagina + 1);
      _itens.addAll(resultado.itens);
      _pagina = resultado.numero;
      _temMais = !resultado.ultima;
    } on ApiException catch (e) {
      _erro = e.descricao;
    } finally {
      _carregandoMais = false;
      _avisar();
    }
  }

  /// Executa uma ação (excluir, alterar status...) e recarrega a lista.
  /// Devolve a mensagem de erro, ou null se deu certo.
  @protected
  Future<String?> executar(Future<void> Function() acao) async {
    try {
      await acao();
      await carregar();
      return null;
    } on ApiException catch (e) {
      return e.descricao;
    }
  }

  void _avisar() {
    if (!_descartado) notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
