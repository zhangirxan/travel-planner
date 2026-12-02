// plain functions, so they are unit-tested without a widget

String? validateBudget(String? v) {
  final text = (v ?? '').trim().replaceAll(' ', '');
  if (text.isEmpty) return 'Enter a budget, 0 is fine';
  final n = num.tryParse(text);
  if (n == null) return 'Only digits';
  if (n < 0) return 'Can\'t be negative';
  if (n > 100000000) return 'That\'s a lot, check it';
  return null;
}

// depends on another field: shown under the end date
String? validateEndDate(DateTime? start, DateTime? end) {
  if (end == null) return 'Pick the last day';
  if (start != null && !end.isAfter(start)) {
    return 'Must be after the start date';
  }
  return null;
}

String? validateStartDate(DateTime? start) =>
    start == null ? 'Pick the first day' : null;

String? validateNotes(String? v) =>
    (v ?? '').length > 300 ? 'Keep it under 300 characters' : null;
