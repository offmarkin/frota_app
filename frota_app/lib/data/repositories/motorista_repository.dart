import '../../models/motorista.dart';
import '../../models/page_result.dart';
import '../services/api_client.dart';

class MotoristaRepository {
  MotoristaRepository(this._api);
  final ApiClient _api;

  Future<PageResult<Motorista>> listar({bool? ativo, int pagina = 0, int tamanho = 20}) async {
    final json = await _api.get('/motoristas', query: {
      'ativo': ativo,
      'page': pagina,
      'size': tamanho,
      'sort': 'nome,asc',
    });
    return PageResult.fromHal(json, 'motoristas', Motorista.fromJson);
  }

  Future<List<Motorista>> listarTodos({bool? ativo}) async => (await listar(ativo: ativo, tamanho: 500)).itens;

  Future<Motorista> buscar(int id) async => Motorista.fromJson(await _api.get('/motoristas/$id'));

  Future<Motorista> criar(MotoristaRequest req) async =>
      Motorista.fromJson(await _api.post('/motoristas', req.toJson()));

  Future<Motorista> atualizar(int id, MotoristaRequest req) async =>
      Motorista.fromJson(await _api.put('/motoristas/$id', req.toJson()));

  /// Exclusão lógica.
  Future<void> inativar(int id) => _api.delete('/motoristas/$id');
}
