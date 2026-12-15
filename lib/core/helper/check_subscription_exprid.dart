bool? checksubscriptionExpired(DateTime? date) {
  if (date == null) return null;

  final today = DateTime.now();
  final endDate = DateTime(date.year, date.month, date.day);
  final todayDate = DateTime(today.year, today.month, today.day);

  return !endDate.isAfter(todayDate);
}
