import '../../models/documento.dart';
import '../../models/enums.dart';
import '../../models/page_result.dart';
import '../services/api_client.dart';

class DocumentoRepository {
  DocumentoRepository(this._api);
  final ApiClient _api;

  Future<PageResult<Documento>> listar({
    TipoDocumento? tipo,
    int? veiculoId,
    int? motoristaId,
    int pagina = 0,
    int tamanho = 20,
  }) async {
    final json = await _api.get('/documentos', query: {
      'tipo': tipo?.name,
      'veiculoId': veiculoId,
      'motoristaId': motoristaId,
      'page': pagina,
      'size': tamanho,
      'sort': 'dataVencimento,asc',
    });
    return PageResult.fromHal(json, 'documentos', Documento.fromJson);
  }

  /// Documentos vencidos ou que vencem nos próximos [dias] dias.
  Future<List<Documento>> vencimentos({int dias = 30}) async {
    final json = await _api.get('/documentos/vencimentos', query: {'dias': dias});
    return lerEmbedded(json, 'documentos', Documento.fromJson);
  }

  Future<Documento> criar(DocumentoRequest req) async =>
      Documento.fromJson(await _api.post('/documentos', req.toJson()));

  Future<Documento> atualizar(int id, DocumentoRequest req) async =>
      Documento.fromJson(await _api.put('/documentos/$id', req.toJson()));

  Future<void> excluir(int id) => _api.delete('/documentos/$id');
}
