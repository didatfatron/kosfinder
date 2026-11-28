/// Utilitas pemformatan nominal harga ke format Rupiah yang konsisten.
abstract final class CurrencyFormatter {
  /// Memformat [amount] menjadi nominal Rupiah tanpa akhiran periode,
  /// misalnya `Rp150.000`.
  static String formatRupiah(int amount) {
    final isNegative = amount < 0;
    final digits = amount.abs().toString();
    final buffer = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }

    return '${isNegative ? '-' : ''}Rp$buffer';
  }

  /// Memformat [amount] menjadi nominal harga bulanan dalam Rupiah,
  /// misalnya `Rp150.000/bulan`.
  static String formatMonthlyRupiah(int amount) {
    return '${formatRupiah(amount)}/bulan';
  }
}
