import 'package:intl/intl.dart';

class CurrencyFormatter {
  static String format(double amount) {
    final format = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '',
      decimalDigits: 2,
    );
    return format.format(amount).trim();
  }

  static String formatWithComma(double amount) {
    if (amount == 0) return '0.00';
    return format(amount);
  }
}
