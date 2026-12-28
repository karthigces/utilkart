import 'package:flutter_test/flutter_test.dart';
import 'package:utilkart/features/bmi_calculator/domain/bmi_calculator.dart';

void main() {
  const calculator = BmiCalculator();

  test('calculates BMI and category', () {
    final result = calculator.calculate(weightKg: 70, heightCm: 175);
    expect(result.value, closeTo(22.86, 0.01));
    expect(result.category, 'Healthy range');
  });

  test('rejects non-positive height', () {
    expect(
      () => calculator.calculate(weightKg: 70, heightCm: 0),
      throwsArgumentError,
    );
  });
}
