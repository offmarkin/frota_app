// Enums espelhando os da API. O "name" do enum Dart é exatamente o valor
// que a API envia/recebe (ex.: StatusVeiculo.EM_MANUTENCAO -> "EM_MANUTENCAO").
// ignore_for_file: constant_identifier_names

T? _porNome<T extends Enum>(List<T> valores, dynamic nome) {
  if (nome == null) return null;
  for (final v in valores) {
    if (v.name == nome.toString()) return v;
  }
  return null;
}

enum StatusVeiculo {
  ATIVO('Ativo'),
  EM_MANUTENCAO('Em manutenção'),
  INATIVO('Inativo');

  const StatusVeiculo(this.rotulo);
  final String rotulo;
  static StatusVeiculo? fromJson(dynamic v) => _porNome(values, v);
}

enum TipoCombustivel {
  GASOLINA('Gasolina'),
  ETANOL('Etanol'),
  FLEX('Flex'),
  DIESEL('Diesel'),
  GNV('GNV'),
  ELETRICO('Elétrico');

  const TipoCombustivel(this.rotulo);
  final String rotulo;
  static TipoCombustivel? fromJson(dynamic v) => _porNome(values, v);
}

enum CategoriaCnh {
  A,
  B,
  C,
  D,
  E,
  AB,
  AC,
  AD,
  AE;

  String get rotulo => name;
  static CategoriaCnh? fromJson(dynamic v) => _porNome(values, v);
}

enum TipoManutencao {
  PREVENTIVA('Preventiva'),
  CORRETIVA('Corretiva');

  const TipoManutencao(this.rotulo);
  final String rotulo;
  static TipoManutencao? fromJson(dynamic v) => _porNome(values, v);
}

enum TipoDocumento {
  CNH('CNH'),
  LICENCIAMENTO('Licenciamento'),
  SEGURO('Seguro'),
  IPVA('IPVA'),
  OUTRO('Outro');

  const TipoDocumento(this.rotulo);
  final String rotulo;

  /// CNH pertence ao motorista; os demais pertencem ao veículo.
  bool get doMotorista => this == TipoDocumento.CNH;
  static TipoDocumento? fromJson(dynamic v) => _porNome(values, v);
}

enum SituacaoVencimento {
  VENCIDO('Vencido'),
  A_VENCER('A vencer'),
  EM_DIA('Em dia');

  const SituacaoVencimento(this.rotulo);
  final String rotulo;
  static SituacaoVencimento? fromJson(dynamic v) => _porNome(values, v);
}

enum SituacaoViagem {
  EM_ANDAMENTO('Em andamento'),
  FINALIZADA('Finalizada');

  const SituacaoViagem(this.rotulo);
  final String rotulo;
  static SituacaoViagem? fromJson(dynamic v) => _porNome(values, v);
}
