import '../core/formatters.dart';
import 'enums.dart';

class Abastecimento {
  final int id;
  final int veiculoId;
  final String? placa;
  final int? motoristaId;
  final String? motoristaNome;
  final DateTime data;
  final int km;
  final double litros;
  final double valorTotal;
  final double? precoPorLitro;
  final TipoCombustivel? combustivel;
  final bool tanqueCheio;
  final String? posto;
  final int? kmPercorridos;
  final double? consumoKmL;

  const Abastecimento({
    required this.id,
    required this.veiculoId,
    this.placa,
    this.motoristaId,
    this.motoristaNome,
    required this.data,
    required this.km,
    required this.litros,
    required this.valorTotal,
    this.precoPorLitro,
    this.combustivel,
    required this.tanqueCheio,
    this.posto,
    this.kmPercorridos,
    this.consumoKmL,
  });

  factory Abastecimento.fromJson(Map<String, dynamic> json) => Abastecimento(
        id: lerInt(json['id'])!,
        veiculoId: lerInt(json['veiculoId']) ?? 0,
        placa: json['placa'],
        motoristaId: lerInt(json['motoristaId']),
        motoristaNome: json['motoristaNome'],
        data: lerData(json['data']) ?? DateTime.now(),
        km: lerInt(json['km']) ?? 0,
        litros: lerDouble(json['litros']) ?? 0,
        valorTotal: lerDouble(json['valorTotal']) ?? 0,
        precoPorLitro: lerDouble(json['precoPorLitro']),
        combustivel: TipoCombustivel.fromJson(json['combustivel']),
        tanqueCheio: json['tanqueCheio'] ?? false,
        posto: json['posto'],
        kmPercorridos: lerInt(json['kmPercorridos']),
        consumoKmL: lerDouble(json['consumoKmL']),
      );
}

class AbastecimentoRequest {
  final int veiculoId;
  final int? motoristaId;
  final DateTime data;
  final int km;
  final double litros;
  final double valorTotal;
  final TipoCombustivel? combustivel;
  final bool tanqueCheio;
  final String? posto;

  const AbastecimentoRequest({
    required this.veiculoId,
    this.motoristaId,
    required this.data,
    required this.km,
    required this.litros,
    required this.valorTotal,
    this.combustivel,
    required this.tanqueCheio,
    this.posto,
  });

  Map<String, dynamic> toJson() => {
        'veiculoId': veiculoId,
        if (motoristaId != null) 'motoristaId': motoristaId,
        'data': dataIso(data),
        'km': km,
        'litros': litros,
        'valorTotal': valorTotal,
        if (combustivel != null) 'combustivel': combustivel!.name,
        'tanqueCheio': tanqueCheio,
        if (posto != null && posto!.isNotEmpty) 'posto': posto,
      };
}
