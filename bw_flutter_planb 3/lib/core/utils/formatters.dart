// Shared formatting utilities used across the UI layer.
// Pure Dart — no Flutter imports.
import 'package:intl/intl.dart';

abstract class Fmt {
  static final _currency = NumberFormat.currency(symbol: r'$', decimalDigits: 0);
  static final _currencyDec = NumberFormat.currency(symbol: r'$', decimalDigits: 2);

  static String cash(double amount) => _currency.format(amount.abs());
  static String cashDec(double amount) => _currencyDec.format(amount.abs());
  static String delta(double amount) =>
      amount >= 0 ? '+${_currency.format(amount)}' : '−${_currency.format(-amount)}';
  static String pct(double v) => '${v.toStringAsFixed(0)}%';
  static String dayNumber(int d) => 'DAY $d';
  static String moniker(String name) {
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}