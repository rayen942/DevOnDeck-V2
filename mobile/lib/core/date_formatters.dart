const _frenchMonthAbbreviations = [
  'janv.',
  'févr.',
  'mars',
  'avr.',
  'mai',
  'juin',
  'juil.',
  'août',
  'sept.',
  'oct.',
  'nov.',
  'déc.',
];

String formatFrenchDate(String raw, {bool includeTime = false}) {
  final parsedDate = DateTime.tryParse(raw);
  if (parsedDate == null) return raw;
  final date = parsedDate.toLocal();

  final datePart =
      '${date.day} ${_frenchMonthAbbreviations[date.month - 1]} ${date.year}';
  if (!includeTime) return datePart;

  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$datePart à $hour:$minute';
}
