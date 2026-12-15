import 'package:flutter/foundation.dart';

import '../core/formatters.dart';
import '../data/repositories/dashboard_repository.dart';
import '../data/repositories/documento_repository.dart';
import '../data/repositories/manutencao_repository.dart';
import '../data/services/api_client.dart';
import '../models/dashboard.dart';
import '../models/documento.dart';
import '../models/manutencao.dart';

enum PeriodoCustos { mesAtual, anoAtual, ultimos12Meses, personalizado }

class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel(this._dashboard, this._manutencoes, this._documentos);
  final DashboardRepository _dashboard;
  final ManutencaoRepository _manutencoes;
  final DocumentoRepository _documentos;

  // ---------- Resumo ----------
  ResumoFrota? _resumo;
  ResumoFrota? get resumo => _resumo;
  List<AlertaManutencao> _alertas = [];
  List<AlertaManutencao> get alertas => List.unmodifiable(_alertas);
  List<Documento> _vencimentos = [];
  List<Documento> get vencimentos => List.unmodifiable(_vencimentos);
  bool _carregandoResumo = false;
  bool get carregandoResumo => _carregandoResumo;
  String? _erroResumo;
  String? get erroResumo => _erroResumo;

  Future<void> carregarResumo() async {
    _carregandoResumo = true;
    _erroResumo = null;
    notifyListeners();
    try {
      final resultados = await Future.wait([
        _dashboard.resumo(),
        _manutencoes.alertas(antecedenciaKm: 1000, antecedenciaDias: 30),
        _documentos.vencimentos(dias: 30),
      ]);
      _resumo = resultados[0] as ResumoFrota;
      _alertas = resultados[1] as List<AlertaManutencao>;
      _vencimentos = resultados[2] as List<Documento>;
    } on ApiException catch (e) {
      _erroResumo = e.descricao;
    } finally {
      _carregandoResumo = false;
      notifyListeners();
    }
  }

  // ---------- Custos ----------
  PeriodoCustos _periodo = PeriodoCustos.mesAtual;
  PeriodoCustos get periodo => _periodo;
  DateTime _inicio = DateTime(hoje().year, hoje().month, 1);
  DateTime get inicio => _inicio;
  DateTime _fim = hoje();
  DateTime get fim => _fim;

  DashboardCustos? _custos;
  DashboardCustos? get custos => _custos;
  bool _carregandoCustos = false;
  bool get carregandoCustos => _carregandoCustos;
  String? _erroCustos;
  String? get erroCustos => _erroCustos;

  void escolherPeriodo(PeriodoCustos periodo, {DateTime? inicio, DateTime? fim}) {
    final h = hoje();
    _periodo = periodo;
    switch (periodo) {
      case PeriodoCustos.mesAtual:
        _inicio = DateTime(h.year, h.month, 1);
        _fim = h;
      case PeriodoCustos.anoAtual:
        _inicio = DateTime(h.year, 1, 1);
        _fim = h;
      case PeriodoCustos.ultimos12Meses:
        _inicio = DateTime(h.year - 1, h.month, h.day + 1);
        _fim = h;
      case PeriodoCustos.personalizado:
        _inicio = inicio ?? _inicio;
        _fim = fim ?? _fim;
    }
    carregarCustos();
  }

  Future<void> carregarCustos() async {
    _carregandoCustos = true;
    _erroCustos = null;
    notifyListeners();
    try {
      _custos = await _dashboard.custos(inicio: _inicio, fim: _fim);
    } on ApiException catch (e) {
      _erroCustos = e.descricao;
    } finally {
      _carregandoCustos = false;
      notifyListeners();
    }
  }
}
