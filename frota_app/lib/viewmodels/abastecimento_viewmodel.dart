import '../data/repositories/abastecimento_repository.dart';
import '../models/abastecimento.dart';
import '../models/page_result.dart';
import 'paged_list_viewmodel.dart';

class AbastecimentoListViewModel extends PagedListViewModel<Abastecimento> {
  /// [veiculoId] opcional: na tela de detalhe do veículo a lista vem filtrada.
  AbastecimentoListViewModel(this._repo, {this.veiculoId});
  final AbastecimentoRepository _repo;
  final int? veiculoId;

  @override
  Future<PageResult<Abastecimento>> buscarPagina(int pagina) => _repo.listar(veiculoId: veiculoId, pagina: pagina);

  Future<String?> excluir(Abastecimento a) => executar(() => _repo.excluir(a.id));
}
