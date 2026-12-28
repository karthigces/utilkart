import 'package:flutter_test/flutter_test.dart';
import 'package:utilkart/features/days_calculator/domain/days_calculator.dart';

void main() {
  const calculator = DaysCalculator();

  test('calculates difference between calendar dates', () {
    expect(
      calculator.differenceInDays(DateTime(2026, 1, 1), DateTime(2026, 1, 10)),
      9,
    );
  });

  test('ignores time-of-day components', () {
    expect(
      calculator.differenceInDays(
        DateTime(2026, 1, 1, 23, 59),
        DateTime(2026, 1, 2, 0, 1),
      ),
      1,
    );
  });

  test('adds calendar days', () {
    expect(
      calculator.addDays(DateTime(2026, 1, 31), 1),
      DateTime(2026, 2, 1),
    );
  });
}
