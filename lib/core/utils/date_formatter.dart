import 'package:intl/intl.dart';

class DateFormatter {
  static String formatTime(DateTime dateTime) {
    return DateFormat('HH:mm').format(dateTime);
  }

  static String formatDayName(DateTime dateTime) {
    // Indonesian day names or short day
    final dayOfWeek = DateFormat('E', 'id_ID').format(dateTime);
    return dayOfWeek;
  }

  static String formatFullDate(DateTime dateTime) {
    return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(dateTime);
  }

  static String formatShortDate(DateTime dateTime) {
    return DateFormat('d MMM', 'id_ID').format(dateTime);
  }

  /// "Hari ini" / "Besok" untuk dua hari terdekat, selebihnya nama hari.
  ///
  /// Dibandingkan per tanggal kalender, bukan selisih 24 jam — supaya jam 23.00
  /// tetap menyebut besok sebagai "Besok", bukan "Hari ini".
  static String formatRelativeDayName(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(dateTime.year, dateTime.month, dateTime.day);
    final selisih = target.difference(today).inDays;

    if (selisih == 0) return 'Hari ini';
    if (selisih == 1) return 'Besok';
    return formatDayName(dateTime);
  }
}
