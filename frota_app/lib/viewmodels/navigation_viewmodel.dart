import 'package:flutter/material.dart';

/// As seções do menu principal.
enum Secao {
  painel('Painel', Icons.dashboard_outlined, Icons.dashboard),
  veiculos('Veículos', Icons.directions_car_outlined, Icons.directions_car),
  motoristas('Motoristas', Icons.badge_outlined, Icons.badge),
  viagens('Viagens', Icons.alt_route_outlined, Icons.alt_route),
  abastecimentos('Abastecimentos', Icons.local_gas_station_outlined, Icons.local_gas_station),
  manutencoes('Manutenções', Icons.build_outlined, Icons.build),
  documentos('Documentos', Icons.description_outlined, Icons.description);

  const Secao(this.titulo, this.icone, this.iconeSelecionado);
  final String titulo;
  final IconData icone;
  final IconData iconeSelecionado;
}

/// Guarda qual seção está aberta (compartilhado entre o menu lateral do
/// celular e o NavigationRail do Windows).
class NavigationViewModel extends ChangeNotifier {
  Secao _atual = Secao.painel;
  Secao get atual => _atual;

  void irPara(Secao secao) {
    if (secao == _atual) return;
    _atual = secao;
    notifyListeners();
  }
}
