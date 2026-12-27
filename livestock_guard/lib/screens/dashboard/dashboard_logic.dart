// Small helper functions for the dashboard.
// They are kept in their own file so they are easy to test.

// A vaccine counts as "due" when it is late or due within the next 3 days.
const int vaccineDueDays = 3;

bool isVaccineDue({
  required DateTime? nextDueDate,
  required bool courseCompleted,
  required DateTime now,
}) {
  // No next dose, or the course is finished: nothing is due.
  if (courseCompleted || nextDueDate == null) return false;

  // Compare dates only (ignore the time of day).
  final today = DateTime(now.year, now.month, now.day);
  final dueDay = DateTime(nextDueDate.year, nextDueDate.month, nextDueDate.day);
  final lastDay = DateTime(today.year, today.month, today.day + vaccineDueDays);

  return !dueDay.isAfter(lastDay);
}

// True for text like "31.5449, 73.1322" (a GPS position, not a place name).
bool looksLikeCoordinates(String text) {
  return RegExp(r'^\s*-?\d+(\.\d+)?\s*,\s*-?\d+(\.\d+)?\s*$').hasMatch(text);
}
