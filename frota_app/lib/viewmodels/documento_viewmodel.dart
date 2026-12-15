import 'package:flutter/foundation.dart';

import '../data/repositories/documento_repository.dart';
import '../data/services/api_client.dart';
import '../models/documento.dart';
import '../models/enums.dart';
import '../models/page_result.dart';
import 'paged_list_viewmodel.dart';

class DocumentoListViewModel extends PagedListViewModel<Documento> {
  DocumentoListViewModel(this._repo, {this.veiculoId, this.motoristaId});
  final DocumentoRepository _repo;
  final int? veiculoId;
  final int? motoristaId;

  TipoDocumento? _tipo;
  TipoDocumento? get tipo => _tipo;

  void filtrar(TipoDocumento? tipo) {
    _tipo = tipo;
    carregar();
  }

  @override
  Future<PageResult<Documento>> buscarPagina(int pagina) =>
      _repo.listar(tipo: _tipo, veiculoId: veiculoId, motoristaId: motoristaId, pagina: pagina);

  Future<String?> excluir(Documento d) => executar(() => _repo.excluir(d.id));
}

/// Documentos vencidos ou que vencem nos próximos X dias.
class VencimentoViewModel extends ChangeNotifier {
  VencimentoViewModel(this._repo);
  final DocumentoRepository _repo;

  List<Documento> _documentos = [];
  List<Documento> get documentos => List.unmodifiable(_documentos);

  bool _carregando = false;
  bool get carregando => _carregando;

  String? _erro;
  String? get erro => _erro;

  int dias = 30;

  Future<void> carregar() async {
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      _documentos = await _repo.vencimentos(dias: dias);
    } on ApiException catch (e) {
      _erro = e.descricao;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  void alterarDias(int novo) {
    dias = novo;
    carregar();
  }
}
