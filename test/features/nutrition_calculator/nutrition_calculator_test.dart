import 'package:flutter_test/flutter_test.dart';
import 'package:utilkart/features/nutrition_calculator/domain/nutrition_calculator.dart';

void main() {
  const calculator = NutritionCalculator();

  test('returns positive energy and macro estimates', () {
    final result = calculator.calculate(
      const NutritionInput(
        ageYears: 30,
        sex: BiologicalSex.male,
        heightCm: 175,
        weightKg: 70,
        activityLevel: ActivityLevel.moderate,
        goal: NutritionGoal.maintain,
      ),
    );

    expect(result.bmrKcal, greaterThan(0));
    expect(result.maintenanceKcal, greaterThan(result.bmrKcal));
    expect(result.proteinGrams, greaterThan(0));
    expect(result.carbohydrateGrams, greaterThan(0));
    expect(result.fatGrams, greaterThan(0));
  });

  test('rejects age below adult range', () {
    expect(
      () => calculator.calculate(
        const NutritionInput(
          ageYears: 17,
          sex: BiologicalSex.female,
          heightCm: 165,
          weightKg: 60,
          activityLevel: ActivityLevel.sedentary,
          goal: NutritionGoal.maintain,
        ),
      ),
      throwsArgumentError,
    );
  });
}
