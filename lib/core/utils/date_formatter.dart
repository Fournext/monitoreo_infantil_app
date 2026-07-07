class DateFormatter {
  DateFormatter._();

  /// Formatea un string ISO8601 o DateTime en una cadena legible: "22 Jun 2026, 10:30 AM"
  static String formatString(String dateString) {
    try {
      final dateTime = DateTime.parse(dateString).toLocal();
      return format(dateTime);
    } catch (_) {
      return dateString;
    }
  }

  static String format(DateTime dateTime) {
    final localDateTime = dateTime.toLocal();
    final year = localDateTime.year;
    final month = _getMonthName(localDateTime.month);
    final day = localDateTime.day.toString().padLeft(2, '0');
    
    final hour24 = localDateTime.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = localDateTime.minute.toString().padLeft(2, '0');

    return '$day de $month de $year, $hour12:$minute $period';
  }

  static String formatTime(DateTime dateTime) {
    final localDateTime = dateTime.toLocal();
    final hour24 = localDateTime.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = localDateTime.minute.toString().padLeft(2, '0');

    return '$hour12:$minute $period';
  }

  static String _getMonthName(int month) {
    const months = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    if (month >= 1 && month <= 12) {
      return months[month - 1];
    }
    return '';
  }
}
