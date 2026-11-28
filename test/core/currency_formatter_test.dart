import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter', () {
    test('memformat nominal nol dengan benar', () {
      expect(CurrencyFormatter.formatRupiah(0), 'Rp0');
      expect(CurrencyFormatter.formatMonthlyRupiah(0), 'Rp0/bulan');
    });

    test('memformat nominal ribuan dengan pemisah titik', () {
      expect(CurrencyFormatter.formatRupiah(1000), 'Rp1.000');
      expect(CurrencyFormatter.formatMonthlyRupiah(150000), 'Rp150.000/bulan');
      expect(CurrencyFormatter.formatMonthlyRupiah(750000), 'Rp750.000/bulan');
    });

    test('memformat nominal jutaan dengan pemisah titik', () {
      expect(CurrencyFormatter.formatRupiah(1000000), 'Rp1.000.000');
      expect(
        CurrencyFormatter.formatMonthlyRupiah(1500000),
        'Rp1.500.000/bulan',
      );
      expect(
        CurrencyFormatter.formatMonthlyRupiah(12500000),
        'Rp12.500.000/bulan',
      );
    });
  });
}
