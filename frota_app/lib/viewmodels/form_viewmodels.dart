import 'package:flutter/foundation.dart';

import '../data/repositories/abastecimento_repository.dart';
import '../data/repositories/documento_repository.dart';
import '../data/repositories/manutencao_repository.dart';
import '../data/repositories/motorista_repository.dart';
import '../data/repositories/veiculo_repository.dart';
import '../data/repositories/viagem_repository.dart';
import '../data/services/api_client.dart';
import '../models/abastecimento.dart';
import '../models/documento.dart';
import '../models/enums.dart';
import '../models/manutencao.dart';
import '../models/motorista.dart';
import '../models/veiculo.dart';
import '../models/viagem.dart';

/// Base dos ViewModels de formulário: estado de "salvando", erro da API e
/// listas de opções (veículos/motoristas) para os campos de seleção.
abstract class FormViewModel extends ChangeNotifier {
  bool _salvando = false;
  bool get salvando => _salvando;

  String? _erro;
  String? get erro => _erro;

  bool _descartado = false;

  /// Executa o envio. Devolve true se a API aceitou.
  @protected
  Future<bool> enviar(Future<void> Function() acao) async {
    _salvando = true;
    _erro = null;
    _avisar();
    try {
      await acao();
      return true;
    } on ApiException catch (e) {
      _erro = e.descricao;
      return false;
    } finally {
      _salvando = false;
      _avisar();
    }
  }

  @protected
  void avisar() => _avisar();

  void _avisar() {
    if (!_descartado) notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}

/// Mixin para formulários que precisam escolher veículo e/ou motorista.
mixin OpcoesMixin on FormViewModel {
  List<Veiculo> veiculos = [];
  List<Motorista> motoristas = [];
  bool carregandoOpcoes = false;
  String? erroOpcoes;

  Future<void> carregarOpcoes({
    VeiculoRepository? veiculoRepo,
    MotoristaRepository? motoristaRepo,
  }) async {
    carregandoOpcoes = true;
    erroOpcoes = null;
    avisar();
    try {
      if (veiculoRepo != null) {
        veiculos = (await veiculoRepo.listarTodos()).where((v) => v.status != StatusVeiculo.INATIVO).toList();
      }
      if (motoristaRepo != null) motoristas = await motoristaRepo.listarTodos(ativo: true);
    } on ApiException catch (e) {
      erroOpcoes = e.descricao;
    } finally {
      carregandoOpcoes = false;
      avisar();
    }
  }
}

class VeiculoFormViewModel extends FormViewModel {
  VeiculoFormViewModel(this._repo);
  final VeiculoRepository _repo;

  Future<bool> salvar(int? id, VeiculoRequest req) =>
      enviar(() => id == null ? _repo.criar(req) : _repo.atualizar(id, req));
}

class MotoristaFormViewModel extends FormViewModel {
  MotoristaFormViewModel(this._repo, this._documentos);
  final MotoristaRepository _repo;
  final DocumentoRepository _documentos;

  /// CNH mais recente cadastrada em Documentos (na edição).
  Documento? cnhAtual;
  bool carregandoCnh = false;

  /// Guarda o motorista já criado: se a CNH falhar, tentar de novo não cria o motorista duas vezes.
  int? _criadoId;

  Future<void> carregarCnh(int motoristaId) async {
    carregandoCnh = true;
    avisar();
    try {
      final docs = await _documentos.listar(motoristaId: motoristaId, tipo: TipoDocumento.CNH, tamanho: 100);
      final ordenados = [...docs.itens]..sort((a, b) => a.dataVencimento.compareTo(b.dataVencimento));
      cnhAtual = ordenados.isEmpty ? null : ordenados.last;
    } on ApiException {
      cnhAtual = null;
    } finally {
      carregandoCnh = false;
      avisar();
    }
  }

  /// Salva o motorista e, se [validadeCnh] foi informada, cadastra também o
  /// documento CNH (POST /documentos) com o mesmo número. Assim a API já
  /// aceita esse motorista em abastecimentos e viagens.
  Future<bool> salvar(int? id, MotoristaRequest req, {DateTime? emissaoCnh, DateTime? validadeCnh}) {
    return enviar(() async {
      final idExistente = id ?? _criadoId;
      final motorista = idExistente == null ? await _repo.criar(req) : await _repo.atualizar(idExistente, req);
      if (id == null) _criadoId = motorista.id;
      if (emissaoCnh == null || validadeCnh == null) return;
      try {
        await _documentos.criar(DocumentoRequest(
          tipo: TipoDocumento.CNH,
          numero: req.cnhNumero,
          dataEmissao: emissaoCnh,
          dataVencimento: validadeCnh,
          motoristaId: motorista.id,
        ));
      } on ApiException catch (e) {
        throw ApiException(
          status: e.status,
          titulo: e.titulo,
          mensagem: 'O motorista foi salvo, mas a CNH não foi cadastrada: ${e.mensagem}',
          campos: e.campos,
        );
      }
    });
  }
}

class AbastecimentoFormViewModel extends FormViewModel with OpcoesMixin {
  AbastecimentoFormViewModel(this._repo, this._veiculos, this._motoristas);
  final AbastecimentoRepository _repo;
  final VeiculoRepository _veiculos;
  final MotoristaRepository _motoristas;

  Future<void> iniciar() => carregarOpcoes(veiculoRepo: _veiculos, motoristaRepo: _motoristas);

  Future<bool> salvar(AbastecimentoRequest req) => enviar(() => _repo.registrar(req));
}

class ManutencaoFormViewModel extends FormViewModel with OpcoesMixin {
  ManutencaoFormViewModel(this._repo, this._veiculos);
  final ManutencaoRepository _repo;
  final VeiculoRepository _veiculos;

  Future<void> iniciar() => carregarOpcoes(veiculoRepo: _veiculos);

  Future<bool> salvar(int? id, ManutencaoRequest req) =>
      enviar(() => id == null ? _repo.registrar(req) : _repo.atualizar(id, req));
}

class DocumentoFormViewModel extends FormViewModel with OpcoesMixin {
  DocumentoFormViewModel(this._repo, this._veiculos, this._motoristas);
  final DocumentoRepository _repo;
  final VeiculoRepository _veiculos;
  final MotoristaRepository _motoristas;

  Future<void> iniciar() => carregarOpcoes(veiculoRepo: _veiculos, motoristaRepo: _motoristas);

  Future<bool> salvar(int? id, DocumentoRequest req) =>
      enviar(() => id == null ? _repo.criar(req) : _repo.atualizar(id, req));
}

class RetiradaFormViewModel extends FormViewModel with OpcoesMixin {
  RetiradaFormViewModel(this._repo, this._veiculos, this._motoristas);
  final ViagemRepository _repo;
  final VeiculoRepository _veiculos;
  final MotoristaRepository _motoristas;

  /// Só veículos ATIVOS podem ser retirados (a API recusa os demais).
  List<Veiculo> get veiculosDisponiveis => veiculos.where((v) => v.status == StatusVeiculo.ATIVO).toList();

  Future<void> iniciar() => carregarOpcoes(veiculoRepo: _veiculos, motoristaRepo: _motoristas);

  Future<bool> salvar(RetiradaRequest req) => enviar(() => _repo.retirar(req));
}

class DevolucaoFormViewModel extends FormViewModel {
  DevolucaoFormViewModel(this._repo);
  final ViagemRepository _repo;

  Future<bool> salvar(int viagemId, DevolucaoRequest req) => enviar(() => _repo.devolver(viagemId, req));
}
