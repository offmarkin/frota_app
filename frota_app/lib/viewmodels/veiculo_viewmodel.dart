import '../data/repositories/veiculo_repository.dart';
import '../models/enums.dart';
import '../models/page_result.dart';
import '../models/veiculo.dart';
import 'paged_list_viewmodel.dart';

class VeiculoListViewModel extends PagedListViewModel<Veiculo> {
  VeiculoListViewModel(this._repo);
  final VeiculoRepository _repo;

  StatusVeiculo? _filtro;
  StatusVeiculo? get filtro => _filtro;

  void filtrar(StatusVeiculo? status) {
    _filtro = status;
    carregar();
  }

  @override
  Future<PageResult<Veiculo>> buscarPagina(int pagina) => _repo.listar(status: _filtro, pagina: pagina);

  Future<String?> alterarStatus(Veiculo v, StatusVeiculo status) => executar(() => _repo.alterarStatus(v.id, status));

  Future<String?> inativar(Veiculo v) => executar(() => _repo.inativar(v.id));
}
