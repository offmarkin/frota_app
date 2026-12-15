import 'package:flutter/foundation.dart';

import '../data/repositories/manutencao_repository.dart';
import '../data/services/api_client.dart';
import '../models/manutencao.dart';
import '../models/page_result.dart';
import 'paged_list_viewmodel.dart';

class ManutencaoListViewModel extends PagedListViewModel<Manutencao> {
  ManutencaoListViewModel(this._repo, {this.veiculoId});
  final ManutencaoRepository _repo;
  final int? veiculoId;

  @override
  Future<PageResult<Manutencao>> buscarPagina(int pagina) => _repo.listar(veiculoId: veiculoId, pagina: pagina);

  Future<String?> excluir(Manutencao m) => executar(() => _repo.excluir(m.id));
}

/// Alertas de manutenção (vencidas e próximas), com antecedência configurável.
class AlertaManutencaoViewModel extends ChangeNotifier {
  AlertaManutencaoViewModel(this._repo);
  final ManutencaoRepository _repo;

  List<AlertaManutencao> _alertas = [];
  List<AlertaManutencao> get alertas => List.unmodifiable(_alertas);

  bool _carregando = false;
  bool get carregando => _carregando;

  String? _erro;
  String? get erro => _erro;

  int antecedenciaKm = 1000;
  int antecedenciaDias = 30;

  Future<void> carregar() async {
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      _alertas = await _repo.alertas(antecedenciaKm: antecedenciaKm, antecedenciaDias: antecedenciaDias);
    } on ApiException catch (e) {
      _erro = e.descricao;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  void alterarAntecedencia({int? km, int? dias}) {
    if (km != null) antecedenciaKm = km;
    if (dias != null) antecedenciaDias = dias;
    carregar();
  }
}
