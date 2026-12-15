import 'formatters.dart';

/// Validadores usados nos TextFormField (mesmas regras da API, para o usuário
/// ver o erro antes de enviar).
class Validadores {
  Validadores._();

  static String? obrigatorio(String? valor, [String mensagem = 'Campo obrigatório']) {
    if (valor == null || valor.trim().isEmpty) return mensagem;
    return null;
  }

  static String? Function(String?) tamanhoMaximo(int max, {bool obrigatorio = false}) {
    return (valor) {
      if (obrigatorio) {
        final erro = Validadores.obrigatorio(valor);
        if (erro != null) return erro;
      }
      if (valor != null && valor.trim().length > max) return 'Máximo de $max caracteres';
      return null;
    };
  }

  /// Placa antiga (ABC-1234) ou Mercosul (ABC1D23).
  static String? placa(String? valor) {
    final erro = obrigatorio(valor, 'A placa é obrigatória');
    if (erro != null) return erro;
    final normalizada = normalizarPlaca(valor!);
    if (!RegExp(r'^[A-Z]{3}[0-9][A-Z0-9][0-9]{2}$').hasMatch(normalizada)) {
      return 'Placa inválida (use ABC-1234 ou ABC1D23)';
    }
    return null;
  }

  static String normalizarPlaca(String valor) => valor.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

  /// CPF com dígitos verificadores.
  static String? cpf(String? valor) {
    final erro = obrigatorio(valor, 'O CPF é obrigatório');
    if (erro != null) return erro;
    final d = valor!.replaceAll(RegExp(r'\D'), '');
    if (d.length != 11 || RegExp(r'^(\d)\1{10}$').hasMatch(d)) return 'CPF inválido';
    int digito(int tamanho) {
      var soma = 0;
      for (var i = 0; i < tamanho; i++) {
        soma += int.parse(d[i]) * (tamanho + 1 - i);
      }
      final resto = (soma * 10) % 11;
      return resto == 10 ? 0 : resto;
    }

    if (digito(9) != int.parse(d[9]) || digito(10) != int.parse(d[10])) return 'CPF inválido';
    return null;
  }

  static String? cnh(String? valor) {
    final erro = obrigatorio(valor, 'A CNH é obrigatória');
    if (erro != null) return erro;
    if (!RegExp(r'^\d{11}$').hasMatch(valor!.trim())) return 'A CNH deve ter 11 dígitos';
    return null;
  }

  static String? email(String? valor) {
    if (valor == null || valor.trim().isEmpty) return null; // opcional
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(valor.trim())) return 'E-mail inválido';
    return null;
  }

  static String? Function(String?) inteiro({
    bool obrigatorio = true,
    int? min,
    int? max,
    bool positivo = false,
    String? mensagemFaixa,
  }) {
    return (valor) {
      if (valor == null || valor.trim().isEmpty) {
        return obrigatorio ? 'Campo obrigatório' : null;
      }
      final n = parseInteiro(valor);
      if (n == null) return 'Informe um número inteiro';
      if (positivo && n <= 0) return 'Deve ser maior que zero';
      if (n < 0) return 'Não pode ser negativo';
      if ((min != null && n < min) || (max != null && n > max)) {
        return mensagemFaixa ?? 'Valor fora da faixa permitida';
      }
      return null;
    };
  }

  static String? Function(String?) decimal({bool obrigatorio = true, bool positivo = false}) {
    return (valor) {
      if (valor == null || valor.trim().isEmpty) {
        return obrigatorio ? 'Campo obrigatório' : null;
      }
      final n = parseDecimal(valor);
      if (n == null) return 'Valor inválido';
      if (positivo && n <= 0) return 'Deve ser maior que zero';
      if (n < 0) return 'Não pode ser negativo';
      return null;
    };
  }
}
