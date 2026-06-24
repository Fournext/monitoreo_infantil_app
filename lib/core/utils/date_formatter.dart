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
    final year = dateTime.year;
    final month = _getMonthName(dateTime.month);
    final day = dateTime.day.toString().padLeft(2, '0');
    
    final hour24 = dateTime.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');

    return '$day de $month de $year, $hour12:$minute $period';
  }

  static String formatTime(DateTime dateTime) {
    final hour24 = dateTime.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');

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
