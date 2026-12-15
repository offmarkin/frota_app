import '../../models/abastecimento.dart';
import '../../models/page_result.dart';
import '../services/api_client.dart';

class AbastecimentoRepository {
  AbastecimentoRepository(this._api);
  final ApiClient _api;

  Future<PageResult<Abastecimento>> listar({int? veiculoId, int pagina = 0, int tamanho = 20}) async {
    final json = await _api.get('/abastecimentos', query: {
      'veiculoId': veiculoId,
      'page': pagina,
      'size': tamanho,
      'sort': 'data,desc',
    });
    return PageResult.fromHal(json, 'abastecimentos', Abastecimento.fromJson);
  }

  Future<Abastecimento> registrar(AbastecimentoRequest req) async =>
      Abastecimento.fromJson(await _api.post('/abastecimentos', req.toJson()));

  /// A API só permite excluir o abastecimento mais recente do veículo.
  Future<void> excluir(int id) => _api.delete('/abastecimentos/$id');
}
