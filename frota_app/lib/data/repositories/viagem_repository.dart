import '../../models/page_result.dart';
import '../../models/viagem.dart';
import '../services/api_client.dart';

class ViagemRepository {
  ViagemRepository(this._api);
  final ApiClient _api;

  /// [emAndamento]: true = veículos fora agora, false = já devolvidos, null = todas.
  Future<PageResult<Viagem>> listar({
    int? veiculoId,
    int? motoristaId,
    bool? emAndamento,
    int pagina = 0,
    int tamanho = 20,
  }) async {
    final json = await _api.get('/viagens', query: {
      'veiculoId': veiculoId,
      'motoristaId': motoristaId,
      'emAndamento': emAndamento,
      'page': pagina,
      'size': tamanho,
      'sort': 'dataHoraRetirada,desc',
    });
    return PageResult.fromHal(json, 'viagens', Viagem.fromJson);
  }

  Future<Viagem> buscar(int id) async => Viagem.fromJson(await _api.get('/viagens/$id'));

  /// Registra a retirada (abre a viagem).
  Future<Viagem> retirar(RetiradaRequest req) async => Viagem.fromJson(await _api.post('/viagens', req.toJson()));

  /// Registra a devolução (fecha a viagem e atualiza o km do veículo).
  Future<Viagem> devolver(int id, DevolucaoRequest req) async =>
      Viagem.fromJson(await _api.patch('/viagens/$id/devolucao', req.toJson()));

  /// Cancela uma retirada lançada por engano (só em andamento).
  Future<void> cancelar(int id) => _api.delete('/viagens/$id');
}
