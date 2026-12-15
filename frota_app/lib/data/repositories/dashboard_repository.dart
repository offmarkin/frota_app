import '../../core/formatters.dart';
import '../../models/dashboard.dart';
import '../services/api_client.dart';

class DashboardRepository {
  DashboardRepository(this._api);
  final ApiClient _api;

  Future<ResumoFrota> resumo() async => ResumoFrota.fromJson(await _api.get('/dashboard/resumo'));

  Future<DashboardCustos> custos({DateTime? inicio, DateTime? fim}) async {
    final json = await _api.get('/dashboard/custos', query: {
      'inicio': inicio == null ? null : dataIso(inicio),
      'fim': fim == null ? null : dataIso(fim),
    });
    return DashboardCustos.fromJson(json);
  }
}
