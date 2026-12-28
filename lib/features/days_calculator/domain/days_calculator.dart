class DaysCalculator {
  const DaysCalculator();

  /// Returns the absolute number of calendar days between two dates.
  int differenceInDays(DateTime first, DateTime second) {
    final firstDate = DateTime(first.year, first.month, first.day);
    final secondDate = DateTime(second.year, second.month, second.day);
    return secondDate.difference(firstDate).inDays.abs();
  }

  /// Adds [days] calendar days to [date]. Negative values subtract days.
  DateTime addDays(DateTime date, int days) {
    return DateTime(date.year, date.month, date.day).add(Duration(days: days));
  }
}
