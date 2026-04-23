import 'package:intl/intl.dart';

class DateFormatter {
  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('MMM dd, yyyy HH:mm').format(date);
  }

  static String formatMonth(String month) {
    // month format: YYYY-MM
    final parts = month.split('-');
    if (parts.length == 2) {
      final year = parts[0];
      final monthNum = int.tryParse(parts[1]);
      if (monthNum != null) {
        final date = DateTime(int.parse(year), monthNum);
        return DateFormat('MMM yyyy').format(date);
      }
    }
    return month;
  }
}

