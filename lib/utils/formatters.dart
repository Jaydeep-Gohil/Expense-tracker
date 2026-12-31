import '../models/business.dart';

class AppFormatters {
  const AppFormatters._();

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String shortMonth(int month) => _shortMonths[(month - 1).clamp(0, 11)];

  static String ordinalDate(DateTime date) {
    final day = date.day;
    final String suffix;
    if (day >= 11 && day <= 13) {
      suffix = 'th';
    } else {
      switch (day % 10) {
        case 1:
          suffix = 'st';
          break;
        case 2:
          suffix = 'nd';
          break;
        case 3:
          suffix = 'rd';
          break;
        default:
          suffix = 'th';
      }
    }
    return '$day$suffix ${shortMonth(date.month)} ${date.year}';
  }

  static String currency(num value, {String currencyCode = 'INR'}) {
    final symbol = Business.currencySymbolFor(currencyCode);
    final isNeg = value < 0;
    final abs = value.abs();
    final formatted = abs == abs.roundToDouble()
        ? _groupDigits(abs.toInt().toString())
        : '${_groupDigits(abs.toStringAsFixed(2).split('.')[0])}.${abs.toStringAsFixed(2).split('.')[1]}';
    return '${isNeg ? '-' : ''}$symbol$formatted';
  }

  static String _groupDigits(String digits) {
    if (digits.length <= 3) return digits;
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final posFromRight = digits.length - i;
      buffer.write(digits[i]);
      if (posFromRight > 1 && posFromRight % 3 == 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }
}
