final _dayPattern = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$');

String dayText(DateTime day) =>
    '${'${day.day}'.padLeft(2, '0')}/${'${day.month}'.padLeft(2, '0')}'
    '/${day.year}';

DateTime? parseDay(String text) {
  final match = _dayPattern.firstMatch(text.trim());
  if (match == null) return null;
  final [day, month, year] = [
    for (final part in match.groups([1, 2, 3])) int.parse(part ?? ''),
  ];
  final date = DateTime(year, month, day);
  return date.month == month && date.day == day ? date : null;
}
