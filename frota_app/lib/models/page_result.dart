/// Uma página de resultados no formato HAL que a API devolve:
/// {"_embedded": {"veiculos": [...]}, "page": {"number":0, "size":10, "totalElements":1, "totalPages":1}}
/// Quando a lista é vazia a API não manda "_embedded".
class PageResult<T> {
  final List<T> itens;
  final int numero;
  final int totalPaginas;
  final int totalElementos;

  const PageResult({
    required this.itens,
    required this.numero,
    required this.totalPaginas,
    required this.totalElementos,
  });

  bool get ultima => numero + 1 >= totalPaginas;

  factory PageResult.fromHal(
    dynamic json,
    String relacao,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final itens = lerEmbedded(json, relacao, fromJson);
    final page = (json is Map ? json['page'] : null) as Map<String, dynamic>?;
    return PageResult(
      itens: itens,
      numero: (page?['number'] as num?)?.toInt() ?? 0,
      totalPaginas: (page?['totalPages'] as num?)?.toInt() ?? 1,
      totalElementos: (page?['totalElements'] as num?)?.toInt() ?? itens.length,
    );
  }
}

/// Lê a lista dentro de "_embedded" (também usada em respostas sem paginação).
List<T> lerEmbedded<T>(dynamic json, String relacao, T Function(Map<String, dynamic>) fromJson) {
  if (json is! Map) return [];
  final embedded = json['_embedded'];
  if (embedded is! Map) return [];
  final lista = embedded[relacao];
  if (lista is! List) return [];
  return lista.map((e) => fromJson(e as Map<String, dynamic>)).toList();
}
