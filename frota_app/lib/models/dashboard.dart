import '../core/formatters.dart';

/// GET /dashboard/resumo
class ResumoFrota {
  final int veiculosAtivos;
  final int veiculosEmManutencao;
  final int veiculosEmUso;
  final int motoristasAtivos;
  final int manutencoesVencidas;
  final int manutencoesProximas;
  final int documentosVencidos;
  final int documentosAVencer;

  const ResumoFrota({
    required this.veiculosAtivos,
    required this.veiculosEmManutencao,
    required this.veiculosEmUso,
    required this.motoristasAtivos,
    required this.manutencoesVencidas,
    required this.manutencoesProximas,
    required this.documentosVencidos,
    required this.documentosAVencer,
  });

  factory ResumoFrota.fromJson(Map<String, dynamic> json) => ResumoFrota(
        veiculosAtivos: lerInt(json['veiculosAtivos']) ?? 0,
        veiculosEmManutencao: lerInt(json['veiculosEmManutencao']) ?? 0,
        veiculosEmUso: lerInt(json['veiculosEmUso']) ?? 0,
        motoristasAtivos: lerInt(json['motoristasAtivos']) ?? 0,
        manutencoesVencidas: lerInt(json['manutencoesVencidas']) ?? 0,
        manutencoesProximas: lerInt(json['manutencoesProximas']) ?? 0,
        documentosVencidos: lerInt(json['documentosVencidos']) ?? 0,
        documentosAVencer: lerInt(json['documentosAVencer']) ?? 0,
      );
}

/// Um veículo dentro de GET /dashboard/custos
class CustoVeiculo {
  final int veiculoId;
  final String placa;
  final String? modelo;
  final double custoCombustivel;
  final double custoManutencao;
  final double custoDocumentos;
  final double custoTotal;
  final double litros;
  final int kmRodados;
  final double? consumoMedioKmL;
  final double? custoPorKm;

  const CustoVeiculo({
    required this.veiculoId,
    required this.placa,
    this.modelo,
    required this.custoCombustivel,
    required this.custoManutencao,
    required this.custoDocumentos,
    required this.custoTotal,
    required this.litros,
    required this.kmRodados,
    this.consumoMedioKmL,
    this.custoPorKm,
  });

  factory CustoVeiculo.fromJson(Map<String, dynamic> json) => CustoVeiculo(
        veiculoId: lerInt(json['veiculoId']) ?? 0,
        placa: json['placa'] ?? '',
        modelo: json['modelo'],
        custoCombustivel: lerDouble(json['custoCombustivel']) ?? 0,
        custoManutencao: lerDouble(json['custoManutencao']) ?? 0,
        custoDocumentos: lerDouble(json['custoDocumentos']) ?? 0,
        custoTotal: lerDouble(json['custoTotal']) ?? 0,
        litros: lerDouble(json['litros']) ?? 0,
        kmRodados: lerInt(json['kmRodados']) ?? 0,
        consumoMedioKmL: lerDouble(json['consumoMedioKmL']),
        custoPorKm: lerDouble(json['custoPorKm']),
      );
}

/// GET /dashboard/custos?inicio=&fim=
class DashboardCustos {
  final DateTime inicio;
  final DateTime fim;
  final double custoTotalFrota;
  final double custoCombustivel;
  final double custoManutencao;
  final double custoDocumentos;
  final List<CustoVeiculo> veiculos;

  const DashboardCustos({
    required this.inicio,
    required this.fim,
    required this.custoTotalFrota,
    required this.custoCombustivel,
    required this.custoManutencao,
    required this.custoDocumentos,
    required this.veiculos,
  });

  factory DashboardCustos.fromJson(Map<String, dynamic> json) => DashboardCustos(
        inicio: lerData(json['inicio']) ?? hoje(),
        fim: lerData(json['fim']) ?? hoje(),
        custoTotalFrota: lerDouble(json['custoTotalFrota']) ?? 0,
        custoCombustivel: lerDouble(json['custoCombustivel']) ?? 0,
        custoManutencao: lerDouble(json['custoManutencao']) ?? 0,
        custoDocumentos: lerDouble(json['custoDocumentos']) ?? 0,
        veiculos:
            ((json['veiculos'] as List?) ?? []).map((e) => CustoVeiculo.fromJson(e as Map<String, dynamic>)).toList(),
      );
}
