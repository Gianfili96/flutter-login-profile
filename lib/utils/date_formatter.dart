import 'package:intl/intl.dart';

class DateFormatter {
  static String format(String? isoString) {
    if (isoString == null || isoString.isEmpty) return 'N/D';
    try {
      final DateTime date = DateTime.parse(isoString);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return isoString;
    }
  }
}
