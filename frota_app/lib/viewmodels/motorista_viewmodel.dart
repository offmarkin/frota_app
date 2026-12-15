import '../data/repositories/motorista_repository.dart';
import '../models/motorista.dart';
import '../models/page_result.dart';
import 'paged_list_viewmodel.dart';

class MotoristaListViewModel extends PagedListViewModel<Motorista> {
  MotoristaListViewModel(this._repo);
  final MotoristaRepository _repo;

  /// null = todos, true = só ativos, false = só inativos
  bool? _ativo = true;
  bool? get ativo => _ativo;

  void filtrar(bool? ativo) {
    _ativo = ativo;
    carregar();
  }

  @override
  Future<PageResult<Motorista>> buscarPagina(int pagina) => _repo.listar(ativo: _ativo, pagina: pagina);

  Future<String?> inativar(Motorista m) => executar(() => _repo.inativar(m.id));
}
