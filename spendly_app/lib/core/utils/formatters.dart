import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final NumberFormat _idrFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String rupiah(dynamic value) {
    final num number = value is num
        ? value
        : (num.tryParse(value?.toString() ?? '0') ?? 0);
    return _idrFormat.format(number);
  }

  static String signedRupiah(dynamic value, bool isIncome) {
    final prefix = isIncome ? '+' : '-';
    return '$prefix${rupiah(value)}';
  }

  static String shortDate(String isoDate) {
    try {
      final dt = DateTime.parse(isoDate);
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];
      return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return isoDate;
    }
  }

  static String isoToday() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
