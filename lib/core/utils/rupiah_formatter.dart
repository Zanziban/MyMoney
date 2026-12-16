import 'package:intl/intl.dart';

class RupiahFormatter {
  static final _formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String format(double amount, {bool hide = false}) {
    if (hide) return 'Rp ••••••••';
    return _formatter.format(amount);
  }

  static String formatSigned(double amount, String type) {
    if (type == 'transfer') {
      return _formatter.format(amount.abs());
    }
    final prefix = type == 'income' ? '+' : '-';
    return '$prefix${_formatter.format(amount.abs())}';
  }

  static String formatPlainNumber(double amount) {
    final plain = NumberFormat('#,##0', 'id_ID');
    return plain.format(amount);
  }

  static double parseInput(String raw) {
    final digitsOnly = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return 0;
    return double.tryParse(digitsOnly) ?? 0;
  }
}
