import '../core/formatters.dart';
import 'enums.dart';

/// Retirada e devolução de um veículo (GET /viagens).
class Viagem {
  final int id;
  final int veiculoId;
  final String? placa;
  final String? veiculoModelo;
  final int motoristaId;
  final String? motoristaNome;
  final DateTime dataHoraRetirada;
  final int kmInicial;
  final String? destino;
  final String? finalidade;
  final DateTime? dataHoraDevolucao;
  final int? kmFinal;
  final int? kmPercorridos;
  final SituacaoViagem situacao;
  final String? observacao;

  const Viagem({
    required this.id,
    required this.veiculoId,
    this.placa,
    this.veiculoModelo,
    required this.motoristaId,
    this.motoristaNome,
    required this.dataHoraRetirada,
    required this.kmInicial,
    this.destino,
    this.finalidade,
    this.dataHoraDevolucao,
    this.kmFinal,
    this.kmPercorridos,
    required this.situacao,
    this.observacao,
  });

  bool get emAndamento => situacao == SituacaoViagem.EM_ANDAMENTO;

  /// Tempo com o veículo (até agora, se ainda não devolveu).
  Duration get duracao => (dataHoraDevolucao ?? DateTime.now()).difference(dataHoraRetirada);

  factory Viagem.fromJson(Map<String, dynamic> json) => Viagem(
        id: lerInt(json['id'])!,
        veiculoId: lerInt(json['veiculoId']) ?? 0,
        placa: json['placa'],
        veiculoModelo: json['veiculoModelo'],
        motoristaId: lerInt(json['motoristaId']) ?? 0,
        motoristaNome: json['motoristaNome'],
        dataHoraRetirada: lerData(json['dataHoraRetirada']) ?? DateTime.now(),
        kmInicial: lerInt(json['kmInicial']) ?? 0,
        destino: json['destino'],
        finalidade: json['finalidade'],
        dataHoraDevolucao: lerData(json['dataHoraDevolucao']),
        kmFinal: lerInt(json['kmFinal']),
        kmPercorridos: lerInt(json['kmPercorridos']),
        situacao: SituacaoViagem.fromJson(json['situacao']) ??
            (json['dataHoraDevolucao'] == null ? SituacaoViagem.EM_ANDAMENTO : SituacaoViagem.FINALIZADA),
        observacao: json['observacao'],
      );
}

/// POST /viagens. Data/hora e km inicial são opcionais (a API usa agora e o km atual).
class RetiradaRequest {
  final int veiculoId;
  final int motoristaId;
  final DateTime? dataHoraRetirada;
  final int? kmInicial;
  final String? destino;
  final String? finalidade;

  const RetiradaRequest({
    required this.veiculoId,
    required this.motoristaId,
    this.dataHoraRetirada,
    this.kmInicial,
    this.destino,
    this.finalidade,
  });

  Map<String, dynamic> toJson() => {
        'veiculoId': veiculoId,
        'motoristaId': motoristaId,
        if (dataHoraRetirada != null) 'dataHoraRetirada': dataHoraIso(dataHoraRetirada!),
        if (kmInicial != null) 'kmInicial': kmInicial,
        if (destino != null && destino!.isNotEmpty) 'destino': destino,
        if (finalidade != null && finalidade!.isNotEmpty) 'finalidade': finalidade,
      };
}

/// PATCH /viagens/{id}/devolucao
class DevolucaoRequest {
  final DateTime? dataHoraDevolucao;
  final int kmFinal;
  final String? observacao;

  const DevolucaoRequest({this.dataHoraDevolucao, required this.kmFinal, this.observacao});

  Map<String, dynamic> toJson() => {
        if (dataHoraDevolucao != null) 'dataHoraDevolucao': dataHoraIso(dataHoraDevolucao!),
        'kmFinal': kmFinal,
        if (observacao != null && observacao!.isNotEmpty) 'observacao': observacao,
      };
}
