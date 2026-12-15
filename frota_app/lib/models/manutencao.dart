import '../core/formatters.dart';
import 'enums.dart';

class Manutencao {
  final int id;
  final int veiculoId;
  final String? placa;
  final TipoManutencao? tipo;
  final String servico;
  final String? descricao;
  final DateTime data;
  final int km;
  final double custo;
  final String? oficina;
  final int? proximaKm;
  final DateTime? proximaData;

  const Manutencao({
    required this.id,
    required this.veiculoId,
    this.placa,
    this.tipo,
    required this.servico,
    this.descricao,
    required this.data,
    required this.km,
    required this.custo,
    this.oficina,
    this.proximaKm,
    this.proximaData,
  });

  factory Manutencao.fromJson(Map<String, dynamic> json) => Manutencao(
        id: lerInt(json['id'])!,
        veiculoId: lerInt(json['veiculoId']) ?? 0,
        placa: json['placa'],
        tipo: TipoManutencao.fromJson(json['tipo']),
        servico: json['servico'] ?? '',
        descricao: json['descricao'],
        data: lerData(json['data']) ?? DateTime.now(),
        km: lerInt(json['km']) ?? 0,
        custo: lerDouble(json['custo']) ?? 0,
        oficina: json['oficina'],
        proximaKm: lerInt(json['proximaKm']),
        proximaData: lerData(json['proximaData']),
      );
}

class ManutencaoRequest {
  final int veiculoId;
  final TipoManutencao tipo;
  final String servico;
  final String? descricao;
  final DateTime data;
  final int km;
  final double custo;
  final String? oficina;
  final int? intervaloKm;
  final int? intervaloMeses;

  const ManutencaoRequest({
    required this.veiculoId,
    required this.tipo,
    required this.servico,
    this.descricao,
    required this.data,
    required this.km,
    required this.custo,
    this.oficina,
    this.intervaloKm,
    this.intervaloMeses,
  });

  Map<String, dynamic> toJson() => {
        'veiculoId': veiculoId,
        'tipo': tipo.name,
        'servico': servico,
        if (descricao != null && descricao!.isNotEmpty) 'descricao': descricao,
        'data': dataIso(data),
        'km': km,
        'custo': custo,
        if (oficina != null && oficina!.isNotEmpty) 'oficina': oficina,
        if (intervaloKm != null) 'intervaloKm': intervaloKm,
        if (intervaloMeses != null) 'intervaloMeses': intervaloMeses,
      };
}

/// GET /manutencoes/alertas: vence por km OU por data, o que vier primeiro.
class AlertaManutencao {
  final int manutencaoId;
  final int veiculoId;
  final String? placa;
  final String servico;
  final int? kmAtual;
  final int? proximaKm;
  final int? kmRestantes;
  final DateTime? proximaData;
  final int? diasRestantes;
  final SituacaoVencimento? situacao;
  final String? motivo;

  const AlertaManutencao({
    required this.manutencaoId,
    required this.veiculoId,
    this.placa,
    required this.servico,
    this.kmAtual,
    this.proximaKm,
    this.kmRestantes,
    this.proximaData,
    this.diasRestantes,
    this.situacao,
    this.motivo,
  });

  factory AlertaManutencao.fromJson(Map<String, dynamic> json) => AlertaManutencao(
        manutencaoId: lerInt(json['manutencaoId']) ?? 0,
        veiculoId: lerInt(json['veiculoId']) ?? 0,
        placa: json['placa'],
        servico: json['servico'] ?? '',
        kmAtual: lerInt(json['kmAtual']),
        proximaKm: lerInt(json['proximaKm']),
        kmRestantes: lerInt(json['kmRestantes']),
        proximaData: lerData(json['proximaData']),
        diasRestantes: lerInt(json['diasRestantes']),
        situacao: SituacaoVencimento.fromJson(json['situacao']),
        motivo: json['motivo'],
      );
}
