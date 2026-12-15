import '../core/formatters.dart';
import 'enums.dart';

class Documento {
  final int id;
  final TipoDocumento? tipo;
  final String? numero;
  final DateTime dataEmissao;
  final DateTime dataVencimento;
  final double? valor;
  final int? veiculoId;
  final String? placa;
  final int? motoristaId;
  final String? motoristaNome;
  final String? observacao;
  final int? diasParaVencer;
  final SituacaoVencimento? situacao;

  const Documento({
    required this.id,
    this.tipo,
    this.numero,
    required this.dataEmissao,
    required this.dataVencimento,
    this.valor,
    this.veiculoId,
    this.placa,
    this.motoristaId,
    this.motoristaNome,
    this.observacao,
    this.diasParaVencer,
    this.situacao,
  });

  /// "ABC1D23" ou "Maria Souza", conforme o dono do documento.
  String get dono => placa ?? motoristaNome ?? '-';

  factory Documento.fromJson(Map<String, dynamic> json) => Documento(
        id: lerInt(json['id'])!,
        tipo: TipoDocumento.fromJson(json['tipo']),
        numero: json['numero'],
        dataEmissao: lerData(json['dataEmissao']) ?? DateTime.now(),
        dataVencimento: lerData(json['dataVencimento']) ?? DateTime.now(),
        valor: lerDouble(json['valor']),
        veiculoId: lerInt(json['veiculoId']),
        placa: json['placa'],
        motoristaId: lerInt(json['motoristaId']),
        motoristaNome: json['motoristaNome'],
        observacao: json['observacao'],
        diasParaVencer: lerInt(json['diasParaVencer']),
        situacao: SituacaoVencimento.fromJson(json['situacao']),
      );
}

class DocumentoRequest {
  final TipoDocumento tipo;
  final String? numero;
  final DateTime dataEmissao;
  final DateTime dataVencimento;
  final double? valor;
  final int? veiculoId;
  final int? motoristaId;
  final String? observacao;

  const DocumentoRequest({
    required this.tipo,
    this.numero,
    required this.dataEmissao,
    required this.dataVencimento,
    this.valor,
    this.veiculoId,
    this.motoristaId,
    this.observacao,
  });

  Map<String, dynamic> toJson() => {
        'tipo': tipo.name,
        if (numero != null && numero!.isNotEmpty) 'numero': numero,
        'dataEmissao': dataIso(dataEmissao),
        'dataVencimento': dataIso(dataVencimento),
        if (valor != null) 'valor': valor,
        if (veiculoId != null) 'veiculoId': veiculoId,
        if (motoristaId != null) 'motoristaId': motoristaId,
        if (observacao != null && observacao!.isNotEmpty) 'observacao': observacao,
      };
}
