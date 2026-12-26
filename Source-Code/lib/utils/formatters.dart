import 'package:intl/intl.dart';

class Formatters {
  static String currency(double amount, {String symbol = '₹'}) {
    final formatter = NumberFormat('#,##0.##');
    return '$symbol${formatter.format(amount)}';
  }

  static String compactCurrency(double amount, {String symbol = '₹'}) {
    if (amount >= 1000000) {
      return '$symbol${(amount / 1000000).toStringAsFixed(1)}M';
    }
    if (amount >= 1000) {
      final k = amount / 1000;
      return '$symbol${k.toStringAsFixed(k >= 10 ? 0 : 1)}K';
    }
    return currency(amount, symbol: symbol);
  }

  static String date(DateTime dt) => DateFormat('dd MMM yyyy').format(dt);

  static String shortDate(DateTime dt) => DateFormat('dd MMM').format(dt);

  static String monthLabel(DateTime dt) => DateFormat('MMM').format(dt);

  static String dateTime(DateTime dt) => DateFormat('dd MMM yyyy, hh:mm a').format(dt);

  static String percent(double ratio) {
    final clamped = ratio.clamp(0.0, 9.99);
    return '${(clamped * 100).round()}%';
  }

  static String generateId(String prefix) {
    final now = DateTime.now().microsecondsSinceEpoch;
    return '${prefix}_$now';
  }

  static String escapeCsv(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}
