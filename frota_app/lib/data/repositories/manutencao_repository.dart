import '../../models/manutencao.dart';
import '../../models/page_result.dart';
import '../services/api_client.dart';

class ManutencaoRepository {
  ManutencaoRepository(this._api);
  final ApiClient _api;

  Future<PageResult<Manutencao>> listar({int? veiculoId, int pagina = 0, int tamanho = 20}) async {
    final json = await _api.get('/manutencoes', query: {
      'veiculoId': veiculoId,
      'page': pagina,
      'size': tamanho,
      'sort': 'data,desc',
    });
    return PageResult.fromHal(json, 'manutencoes', Manutencao.fromJson);
  }

  Future<List<AlertaManutencao>> alertas({int antecedenciaKm = 500, int antecedenciaDias = 15}) async {
    final json = await _api.get('/manutencoes/alertas', query: {
      'antecedenciaKm': antecedenciaKm,
      'antecedenciaDias': antecedenciaDias,
    });
    return ((json as List?) ?? []).map((e) => AlertaManutencao.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Manutencao> registrar(ManutencaoRequest req) async =>
      Manutencao.fromJson(await _api.post('/manutencoes', req.toJson()));

  Future<Manutencao> atualizar(int id, ManutencaoRequest req) async =>
      Manutencao.fromJson(await _api.put('/manutencoes/$id', req.toJson()));

  Future<void> excluir(int id) => _api.delete('/manutencoes/$id');
}
