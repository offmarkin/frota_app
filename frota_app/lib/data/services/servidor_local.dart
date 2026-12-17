import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// Situação do servidor local (a Frota API) na versão do PC.
enum EstadoServidor { verificando, iniciando, pronto, erro }

/// Gerenciador da API na versão Windows.
///
/// Ao abrir o app:
///  * se a API já responde na porta configurada, só usa ela (e nunca a encerra);
///  * senão, inicia `frota-api.jar` (que fica ao lado do frota_app.exe) escondido,
///    com `javaw -jar`, e espera ela responder.
///
/// Ao fechar o app, encerra apenas a API que ele mesmo iniciou.
///
/// No Android/iOS nada disso acontece: o app continua usando a URL configurada.
class ServidorLocal extends ChangeNotifier {
  ServidorLocal({required this.baseUrl});

  /// Função para ler a URL da API atual (vem das configurações).
  final String Function() baseUrl;

  static const nomeJar = 'frota-api.jar';
  static const nomeLog = 'frota-api.log';
  static const _tempoMaximo = Duration(seconds: 120);

  EstadoServidor _estado = EstadoServidor.verificando;
  EstadoServidor get estado => _estado;

  String _mensagem = '';
  String get mensagem => _mensagem;

  /// Processo da API iniciado por este app (null se a API já estava rodando).
  Process? _processo;
  IOSink? _log;

  /// O gerenciador só age no Windows e quando a URL aponta para este PC.
  bool get gerenciaNestePc {
    if (kIsWeb || !Platform.isWindows) return false;
    final host = Uri.tryParse(baseUrl().trim())?.host.toLowerCase() ?? '';
    return host == 'localhost' || host == '127.0.0.1' || host == '::1';
  }

  /// Pasta do frota_app.exe (onde ficam o .jar, a pasta data e o log).
  static Directory get pastaDoApp => File(Platform.resolvedExecutable).parent;

  int get _porta {
    final uri = Uri.tryParse(baseUrl().trim());
    if (uri == null || !uri.hasPort) return 8080;
    return uri.port;
  }

  Future<void> iniciar() async {
    if (!gerenciaNestePc) {
      _mudar(EstadoServidor.pronto);
      return;
    }
    _mudar(EstadoServidor.verificando, 'Procurando o servidor…');

    if (await _respondendo()) {
      // Já estava rodando (IntelliJ, outro terminal...): não é nosso, não mexemos.
      _mudar(EstadoServidor.pronto);
      return;
    }

    final jar = File('${pastaDoApp.path}${Platform.pathSeparator}$nomeJar');
    if (!await jar.exists()) {
      _mudar(
        EstadoServidor.erro,
        'O arquivo $nomeJar não foi encontrado.\n\n'
        'Coloque o $nomeJar na mesma pasta do frota_app.exe:\n${pastaDoApp.path}',
      );
      return;
    }

    _mudar(EstadoServidor.iniciando, 'Iniciando servidor…');

    try {
      _processo = await Process.start(
        _comandoJava(),
        ['-jar', jar.path, '--server.port=$_porta'],
        workingDirectory: pastaDoApp.path, // a pasta "data" (banco H2) fica aqui
      );
    } on ProcessException {
      _mudar(
        EstadoServidor.erro,
        'O Java não foi encontrado.\n\n'
        'A pasta "jre" precisa estar ao lado do frota_app.exe:\n${pastaDoApp.path}\n\n'
        'Rode de novo o instalar-servidor.bat nessa pasta.',
      );
      return;
    }

    // A API escreve bastante coisa no console; guardamos tudo num arquivo
    // (e é preciso ler a saída, senão o processo trava quando o buffer enche).
    final processo = _processo!;
    final logFile = File('${pastaDoApp.path}${Platform.pathSeparator}$nomeLog');
    _log = logFile.openWrite();
    final saida = StringBuffer();
    void guardar(List<int> dados) {
      _log?.add(dados);
      if (saida.length < 200000) saida.write(utf8.decode(dados, allowMalformed: true));
    }

    processo.stdout.listen(guardar);
    processo.stderr.listen(guardar);

    int? codigoSaida;
    unawaited(processo.exitCode.then((codigo) {
      codigoSaida = codigo;
      if (identical(_processo, processo)) _processo = null;
    }));

    final limite = DateTime.now().add(_tempoMaximo);
    while (DateTime.now().isBefore(limite)) {
      if (codigoSaida != null) {
        await _log?.flush();
        _mudar(EstadoServidor.erro, _explicarFalha(saida.toString(), logFile.path));
        return;
      }
      if (await _respondendo()) {
        _mudar(EstadoServidor.pronto);
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }

    await encerrar();
    _mudar(
      EstadoServidor.erro,
      'O servidor demorou demais para iniciar.\n\nVeja os detalhes em:\n${logFile.path}',
    );
  }

  /// Encerra a API, mas só se foi este app que a iniciou.
  Future<void> encerrar() async {
    final processo = _processo;
    _processo = null;
    if (processo != null) {
      processo.kill();
      try {
        await processo.exitCode.timeout(const Duration(seconds: 5));
      } on TimeoutException {
        // O Windows encerra mesmo assim (o runner coloca a API num "job" do app).
      }
    }
    await _log?.flush();
    await _log?.close();
    _log = null;
  }

  /// Usa o javaw (sem janela preta). Procura primeiro o Java que vem junto com o
  /// app (pasta "jre" ao lado do frota_app.exe), depois o JAVA_HOME e o PATH.
  String _comandoJava() {
    final embutido = File('${pastaDoApp.path}\\jre\\bin\\javaw.exe');
    if (embutido.existsSync()) return embutido.path;
    final javaHome = Platform.environment['JAVA_HOME'];
    if (javaHome != null && javaHome.isNotEmpty) {
      final javaw = File('$javaHome\\bin\\javaw.exe');
      if (javaw.existsSync()) return javaw.path;
    }
    return 'javaw';
  }

  String _explicarFalha(String saida, String caminhoLog) {
    if (saida.contains('UnsupportedClassVersionError')) {
      return 'O Java instalado é antigo demais.\n\n'
          'A Frota API precisa do Java 21 ou mais novo. Instale, por exemplo, '
          'o Temurin 21 em adoptium.net e abra o app de novo.';
    }
    if (saida.contains('already in use') || saida.contains('Address already in use')) {
      return 'A porta $_porta já está sendo usada por outro programa.\n\n'
          'Feche o programa que está usando a porta ou mude a URL nas configurações.';
    }
    return 'O servidor fechou logo depois de abrir.\n\nVeja os detalhes em:\n$caminhoLog';
  }

  /// Qualquer resposta HTTP na porta conta como "a API está no ar".
  Future<bool> _respondendo() async {
    final cliente = HttpClient()..connectionTimeout = const Duration(seconds: 1);
    try {
      final pedido = await cliente
          .getUrl(Uri(scheme: 'http', host: '127.0.0.1', port: _porta, path: '/'))
          .timeout(const Duration(seconds: 2));
      final resposta = await pedido.close().timeout(const Duration(seconds: 3));
      await resposta.drain<void>();
      return true;
    } catch (_) {
      return false;
    } finally {
      cliente.close(force: true);
    }
  }

  void _mudar(EstadoServidor estado, [String mensagem = '']) {
    _estado = estado;
    _mensagem = mensagem;
    notifyListeners();
  }
}
