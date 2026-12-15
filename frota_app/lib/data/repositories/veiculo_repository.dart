import '../../models/enums.dart';
import '../../models/page_result.dart';
import '../../models/veiculo.dart';
import '../services/api_client.dart';

/// Fonte única da verdade dos veículos: fala com a API via [ApiClient]
/// e converte JSON em modelos.
class VeiculoRepository {
  VeiculoRepository(this._api);
  final ApiClient _api;

  Future<PageResult<Veiculo>> listar({StatusVeiculo? status, int pagina = 0, int tamanho = 20}) async {
    final json = await _api.get('/veiculos', query: {
      'status': status?.name,
      'page': pagina,
      'size': tamanho,
    });
    return PageResult.fromHal(json, 'veiculos', Veiculo.fromJson);
  }

  /// Usado nos campos de seleção dos formulários.
  Future<List<Veiculo>> listarTodos({StatusVeiculo? status}) async =>
      (await listar(status: status, tamanho: 500)).itens;

  Future<Veiculo> buscar(int id) async => Veiculo.fromJson(await _api.get('/veiculos/$id'));

  Future<Veiculo> criar(VeiculoRequest req) async => Veiculo.fromJson(await _api.post('/veiculos', req.toJson()));

  Future<Veiculo> atualizar(int id, VeiculoRequest req) async =>
      Veiculo.fromJson(await _api.put('/veiculos/$id', req.toJson()));

  Future<Veiculo> alterarStatus(int id, StatusVeiculo status) async =>
      Veiculo.fromJson(await _api.patch('/veiculos/$id/status', {'status': status.name}));

  /// Exclusão lógica: a API marca o veículo como INATIVO.
  Future<void> inativar(int id) => _api.delete('/veiculos/$id');
}
