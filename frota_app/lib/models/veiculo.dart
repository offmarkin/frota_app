import '../core/formatters.dart';
import 'enums.dart';

class Veiculo {
  final int id;
  final String placa;
  final String marca;
  final String modelo;
  final int ano;
  final TipoCombustivel? combustivel;
  final int kmAtual;
  final StatusVeiculo status;

  const Veiculo({
    required this.id,
    required this.placa,
    required this.marca,
    required this.modelo,
    required this.ano,
    required this.combustivel,
    required this.kmAtual,
    required this.status,
  });

  String get descricao => '$marca $modelo';

  /// Texto usado em listas de seleção: "ABC1D23 - Volkswagen Saveiro"
  String get rotulo => '$placa - $descricao';

  factory Veiculo.fromJson(Map<String, dynamic> json) => Veiculo(
        id: lerInt(json['id'])!,
        placa: json['placa'] ?? '',
        marca: json['marca'] ?? '',
        modelo: json['modelo'] ?? '',
        ano: lerInt(json['ano']) ?? 0,
        combustivel: TipoCombustivel.fromJson(json['combustivel']),
        kmAtual: lerInt(json['kmAtual']) ?? 0,
        status: StatusVeiculo.fromJson(json['status']) ?? StatusVeiculo.ATIVO,
      );
}

/// Corpo enviado no POST/PUT /veiculos.
class VeiculoRequest {
  final String placa;
  final String marca;
  final String modelo;
  final int ano;
  final TipoCombustivel combustivel;
  final int kmAtual;

  const VeiculoRequest({
    required this.placa,
    required this.marca,
    required this.modelo,
    required this.ano,
    required this.combustivel,
    required this.kmAtual,
  });

  Map<String, dynamic> toJson() => {
        'placa': placa,
        'marca': marca,
        'modelo': modelo,
        'ano': ano,
        'combustivel': combustivel.name,
        'kmAtual': kmAtual,
      };
}
