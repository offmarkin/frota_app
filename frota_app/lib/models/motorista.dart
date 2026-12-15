import '../core/formatters.dart';
import 'enums.dart';

class Motorista {
  final int id;
  final String nome;
  final String cpf;
  final String cnhNumero;
  final CategoriaCnh? cnhCategoria;
  final String? telefone;
  final String? email;
  final bool ativo;

  const Motorista({
    required this.id,
    required this.nome,
    required this.cpf,
    required this.cnhNumero,
    required this.cnhCategoria,
    this.telefone,
    this.email,
    required this.ativo,
  });

  factory Motorista.fromJson(Map<String, dynamic> json) => Motorista(
        id: lerInt(json['id'])!,
        nome: json['nome'] ?? '',
        cpf: json['cpf'] ?? '',
        cnhNumero: json['cnhNumero'] ?? '',
        cnhCategoria: CategoriaCnh.fromJson(json['cnhCategoria']),
        telefone: json['telefone'],
        email: json['email'],
        ativo: json['ativo'] ?? true,
      );
}

class MotoristaRequest {
  final String nome;
  final String cpf;
  final String cnhNumero;
  final CategoriaCnh cnhCategoria;
  final String? telefone;
  final String? email;

  const MotoristaRequest({
    required this.nome,
    required this.cpf,
    required this.cnhNumero,
    required this.cnhCategoria,
    this.telefone,
    this.email,
  });

  Map<String, dynamic> toJson() => {
        'nome': nome,
        'cpf': cpf,
        'cnhNumero': cnhNumero,
        'cnhCategoria': cnhCategoria.name,
        if (telefone != null && telefone!.isNotEmpty) 'telefone': telefone,
        if (email != null && email!.isNotEmpty) 'email': email,
      };
}
