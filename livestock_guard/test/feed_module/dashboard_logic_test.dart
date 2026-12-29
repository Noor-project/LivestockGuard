import 'package:flutter_test/flutter_test.dart';
import 'package:livestock_guard/screens/dashboard/dashboard_logic.dart';

void main() {
  // Pretend today is 26 December 2026.
  final now = DateTime(2026, 12, 26, 15, 30);

  group('isVaccineDue', () {
    test('due today is due', () {
      expect(
        isVaccineDue(
          nextDueDate: DateTime(2026, 12, 26),
          courseCompleted: false,
          now: now,
        ),
        true,
      );
    });

    test('overdue is due', () {
      expect(
        isVaccineDue(
          nextDueDate: DateTime(2026, 12, 20),
          courseCompleted: false,
          now: now,
        ),
        true,
      );
    });

    test('due in 3 days is due', () {
      expect(
        isVaccineDue(
          nextDueDate: DateTime(2026, 12, 29),
          courseCompleted: false,
          now: now,
        ),
        true,
      );
    });

    test('due in 4 days is not due yet', () {
      expect(
        isVaccineDue(
          nextDueDate: DateTime(2026, 12, 30),
          courseCompleted: false,
          now: now,
        ),
        false,
      );
    });

    test('completed course is never due', () {
      expect(
        isVaccineDue(
          nextDueDate: DateTime(2026, 12, 20),
          courseCompleted: true,
          now: now,
        ),
        false,
      );
    });

    test('no next date is not due', () {
      expect(
        isVaccineDue(nextDueDate: null, courseCompleted: false, now: now),
        false,
      );
    });
  });

  group('looksLikeCoordinates', () {
    test('GPS numbers are detected', () {
      expect(looksLikeCoordinates('31.5449, 73.1322'), true);
    });

    test('a village name is not coordinates', () {
      expect(looksLikeCoordinates('Chak 123, Faisalabad'), false);
    });

    test('a city name is not coordinates', () {
      expect(looksLikeCoordinates('Faisalabad'), false);
    });
  });
}
