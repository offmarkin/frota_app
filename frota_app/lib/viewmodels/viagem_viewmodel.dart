import '../data/repositories/viagem_repository.dart';
import '../models/page_result.dart';
import '../models/viagem.dart';
import 'paged_list_viewmodel.dart';

class ViagemListViewModel extends PagedListViewModel<Viagem> {
  ViagemListViewModel(this._repo, {this.veiculoId, this.motoristaId});
  final ViagemRepository _repo;
  final int? veiculoId;
  final int? motoristaId;

  /// null = todas, true = em andamento, false = finalizadas
  bool? _emAndamento;
  bool? get emAndamento => _emAndamento;

  void filtrar(bool? emAndamento) {
    _emAndamento = emAndamento;
    carregar();
  }

  @override
  Future<PageResult<Viagem>> buscarPagina(int pagina) =>
      _repo.listar(veiculoId: veiculoId, motoristaId: motoristaId, emAndamento: _emAndamento, pagina: pagina);

  Future<String?> cancelar(Viagem v) => executar(() => _repo.cancelar(v.id));
}
