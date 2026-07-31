import 'package:flutter_test/flutter_test.dart';
import 'package:habit_flow/core/utils/date_utils.dart';

DateTime day(int day) => DateTime(2026, 1, day);

void main() {
  group('isSameDay', () {
    test('ignores the time of day', () {
      expect(
        isSameDay(DateTime(2026, 1, 2, 23, 59), DateTime(2026, 1, 2)),
        isTrue,
      );
    });

    test('is false across days', () {
      expect(isSameDay(DateTime(2026, 1, 2), DateTime(2026, 1, 3)), isFalse);
    });
  });

  group('computeStreak', () {
    test('is zero for no completions', () {
      expect(computeStreak(const []), 0);
    });

    test('is one for a single completion', () {
      expect(computeStreak([day(5)]), 1);
    });

    test('counts consecutive days regardless of order', () {
      expect(computeStreak([day(2), day(1), day(3)]), 3);
    });

    test('a gap breaks the streak', () {
      expect(computeStreak([day(1), day(2), day(5)]), 1);
    });

    test('duplicate dates are counted once', () {
      expect(computeStreak([day(1), day(1), day(2)]), 2);
    });
  });

  group('encodeDates / decodeDates', () {
    test('round-trips a list of dates', () {
      final dates = [DateTime(2026, 1, 1), DateTime(2026, 1, 2, 8, 30)];
      expect(decodeDates(encodeDates(dates)), dates);
    });

    test('empty string decodes to an empty list', () {
      expect(decodeDates(''), isEmpty);
    });

    test('a date with separators in its ISO string round-trips', () {
      final date = DateTime(2026, 1, 1, 8, 30, 15, 123);
      expect(decodeDates(encodeDates([date])), [date]);
    });
  });

  group('lastNDays', () {
    test('returns n days ending with the given day', () {
      final days = lastNDays(3, end: DateTime(2026, 1, 3, 17, 0));
      expect(days, [DateTime(2026, 1, 1), DateTime(2026, 1, 2), DateTime(2026, 1, 3)]);
    });
  });
}
