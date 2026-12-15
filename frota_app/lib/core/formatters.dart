/// Funções de formatação usadas pelas telas (moeda, datas, km...).
/// Feitas à mão para não depender de pacotes extras.
library;

String _milhar(String inteiro) {
  final buffer = StringBuffer();
  for (var i = 0; i < inteiro.length; i++) {
    if (i > 0 && (inteiro.length - i) % 3 == 0) buffer.write('.');
    buffer.write(inteiro[i]);
  }
  return buffer.toString();
}

/// 1234.5 -> "1.234,50"
String formatarNumero(num? valor, {int casas = 2}) {
  if (valor == null) return '-';
  final negativo = valor < 0;
  final partes = valor.abs().toStringAsFixed(casas).split('.');
  final texto = casas == 0 ? _milhar(partes[0]) : '${_milhar(partes[0])},${partes[1]}';
  return negativo ? '-$texto' : texto;
}

/// 1234.5 -> "R$ 1.234,50"
String formatarMoeda(num? valor) => valor == null ? '-' : 'R\$ ${formatarNumero(valor)}';

/// 35000 -> "35.000 km"
String formatarKm(num? km) => km == null ? '-' : '${formatarNumero(km, casas: 0)} km';

/// DateTime -> "31/12/2026"
String formatarData(DateTime? data) {
  if (data == null) return '-';
  final d = data.day.toString().padLeft(2, '0');
  final m = data.month.toString().padLeft(2, '0');
  return '$d/$m/${data.year}';
}

/// DateTime -> "2026-12-31" (formato que a API espera)
String dataIso(DateTime data) {
  final m = data.month.toString().padLeft(2, '0');
  final d = data.day.toString().padLeft(2, '0');
  return '${data.year}-$m-$d';
}

DateTime? lerData(dynamic valor) => valor == null ? null : DateTime.tryParse(valor.toString());

double? lerDouble(dynamic valor) => valor == null ? null : (valor as num).toDouble();

int? lerInt(dynamic valor) => valor == null ? null : (valor as num).toInt();

/// Aceita "1.234,56", "1234,56" ou "1234.56".
double? parseDecimal(String? texto) {
  if (texto == null) return null;
  var t = texto.trim().replaceAll('R\$', '').replaceAll(' ', '');
  if (t.isEmpty) return null;
  if (t.contains(',')) t = t.replaceAll('.', '').replaceAll(',', '.');
  return double.tryParse(t);
}

/// Aceita "35.000" ou "35000".
int? parseInteiro(String? texto) {
  if (texto == null) return null;
  final t = texto.trim().replaceAll('.', '').replaceAll(' ', '');
  if (t.isEmpty) return null;
  return int.tryParse(t);
}

/// Hoje sem horas (para comparar datas).
DateTime hoje() {
  final agora = DateTime.now();
  return DateTime(agora.year, agora.month, agora.day);
}

/// DateTime -> "31/12/2026 08:05"
String formatarDataHora(DateTime? data) {
  if (data == null) return '-';
  final h = data.hour.toString().padLeft(2, '0');
  final min = data.minute.toString().padLeft(2, '0');
  return '${formatarData(data)} $h:$min';
}

/// DateTime -> "2026-12-31T08:05:00" (LocalDateTime da API, sem fuso)
String dataHoraIso(DateTime d) {
  String dois(int n) => n.toString().padLeft(2, '0');
  return '${dataIso(d)}T${dois(d.hour)}:${dois(d.minute)}:${dois(d.second)}';
}

/// Duração legível: "2 h 15 min", "3 dias 4 h".
String formatarDuracao(Duration d) {
  if (d.isNegative) return '-';
  if (d.inDays > 0) return '${d.inDays} dia${d.inDays > 1 ? 's' : ''} ${d.inHours % 24} h';
  if (d.inHours > 0) return '${d.inHours} h ${d.inMinutes % 60} min';
  return '${d.inMinutes} min';
}
