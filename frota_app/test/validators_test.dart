import 'package:flutter_test/flutter_test.dart';
import 'package:frota_app/core/formatters.dart';
import 'package:frota_app/core/validators.dart';

void main() {
  group('Validadores', () {
    test('placa antiga e Mercosul', () {
      expect(Validadores.placa('ABC1D23'), isNull);
      expect(Validadores.placa('abc-1234'), isNull);
      expect(Validadores.placa('AB1234'), isNotNull);
      expect(Validadores.placa(''), isNotNull);
    });

    test('CPF com dígitos verificadores', () {
      expect(Validadores.cpf('529.982.247-25'), isNull);
      expect(Validadores.cpf('52998224725'), isNull);
      expect(Validadores.cpf('529.982.247-24'), isNotNull);
      expect(Validadores.cpf('111.111.111-11'), isNotNull);
    });

    test('CNH com 11 dígitos', () {
      expect(Validadores.cnh('01234567890'), isNull);
      expect(Validadores.cnh('1234'), isNotNull);
    });

    test('ano dentro da faixa', () {
      final v = Validadores.inteiro(min: 1950, max: 2100);
      expect(v('2022'), isNull);
      expect(v('1900'), isNotNull);
    });
  });

  group('Formatadores', () {
    test('moeda e km', () {
      expect(formatarMoeda(1234.5), 'R\$ 1.234,50');
      expect(formatarKm(35000), '35.000 km');
      expect(formatarData(DateTime(2026, 3, 1)), '01/03/2026');
      expect(dataIso(DateTime(2026, 3, 1)), '2026-03-01');
    });

    test('parse de números digitados no formato brasileiro', () {
      expect(parseDecimal('1.234,56'), 1234.56);
      expect(parseDecimal('37,5'), 37.5);
      expect(parseDecimal('37.5'), 37.5);
      expect(parseInteiro('35.000'), 35000);
    });
  });
}
