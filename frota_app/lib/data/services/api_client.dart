import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Erro vindo da API (ProblemDetail / RFC 9457) ou de conexão.
class ApiException implements Exception {
  final int? status;
  final String titulo;
  final String mensagem;

  /// Campos inválidos (erro 400 de validação): nomeDoCampo -> mensagem.
  final Map<String, String> campos;

  ApiException({
    this.status,
    required this.titulo,
    required this.mensagem,
    this.campos = const {},
  });

  /// Texto pronto para mostrar ao usuário.
  String get descricao {
    if (campos.isEmpty) return mensagem;
    final lista = campos.entries.map((e) => '• ${e.key}: ${e.value}').join('\n');
    return '$mensagem\n$lista';
  }

  @override
  String toString() => descricao;
}

/// Service da camada de dados: fala HTTP com a API e devolve JSON já decodificado.
/// Não conhece os modelos; quem converte JSON em objeto são os repositories.
class ApiClient {
  ApiClient({required this.baseUrl, http.Client? client}) : _client = client ?? http.Client();

  /// Função para ler a URL base atual (ela pode mudar na tela de configurações).
  final String Function() baseUrl;
  final http.Client _client;

  static const _timeout = Duration(seconds: 15);
  static const _headers = {
    'Content-Type': 'application/json; charset=utf-8',
    'Accept': 'application/hal+json, application/json, application/problem+json',
  };

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    var base = baseUrl().trim();
    if (base.endsWith('/')) base = base.substring(0, base.length - 1);
    final uri = Uri.parse('$base$path');
    final params = <String, String>{};
    query?.forEach((chave, valor) {
      if (valor != null && valor.toString().isNotEmpty) params[chave] = valor.toString();
    });
    return params.isEmpty ? uri : uri.replace(queryParameters: {...uri.queryParameters, ...params});
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _enviar(() => _client.get(_uri(path, query), headers: _headers));

  Future<dynamic> post(String path, Map<String, dynamic> body) =>
      _enviar(() => _client.post(_uri(path), headers: _headers, body: jsonEncode(body)));

  Future<dynamic> put(String path, Map<String, dynamic> body) =>
      _enviar(() => _client.put(_uri(path), headers: _headers, body: jsonEncode(body)));

  Future<dynamic> patch(String path, Map<String, dynamic> body) =>
      _enviar(() => _client.patch(_uri(path), headers: _headers, body: jsonEncode(body)));

  Future<dynamic> delete(String path) => _enviar(() => _client.delete(_uri(path), headers: _headers));

  Future<dynamic> _enviar(Future<http.Response> Function() requisicao) async {
    final http.Response resposta;
    try {
      resposta = await requisicao().timeout(_timeout);
    } on TimeoutException {
      throw ApiException(
        titulo: 'Tempo esgotado',
        mensagem: 'A API não respondeu em ${_timeout.inSeconds}s. Verifique se ela está rodando.',
      );
    } on FormatException {
      throw ApiException(titulo: 'URL inválida', mensagem: 'Confira a URL da API nas configurações.');
    } catch (e) {
      throw ApiException(
        titulo: 'Sem conexão',
        mensagem: 'Não foi possível conectar em ${baseUrl()}.\n'
            'Confira se a API está rodando e a URL nas configurações.',
      );
    }

    final texto = utf8.decode(resposta.bodyBytes);
    final dynamic json = texto.isEmpty ? null : _tentarDecodificar(texto);

    if (resposta.statusCode >= 200 && resposta.statusCode < 300) return json;

    // Erro no padrão ProblemDetail: {title, detail, status, campos}
    final campos = <String, String>{};
    String titulo = 'Erro ${resposta.statusCode}';
    String mensagem = 'A API recusou a operação.';
    if (json is Map<String, dynamic>) {
      titulo = (json['title'] ?? titulo).toString();
      mensagem = (json['detail'] ?? json['message'] ?? mensagem).toString();
      final c = json['campos'];
      if (c is Map) c.forEach((k, v) => campos[k.toString()] = v.toString());
    }
    throw ApiException(status: resposta.statusCode, titulo: titulo, mensagem: mensagem, campos: campos);
  }

  dynamic _tentarDecodificar(String texto) {
    try {
      return jsonDecode(texto);
    } on FormatException {
      return null;
    }
  }
}
