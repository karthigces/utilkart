enum BiologicalSex {
  male,
  female,
}

enum ActivityLevel {
  sedentary(1.2, 'Sedentary'),
  light(1.375, 'Lightly active'),
  moderate(1.55, 'Moderately active'),
  very(1.725, 'Very active'),
  extra(1.9, 'Extra active');

  const ActivityLevel(this.multiplier, this.label);

  final double multiplier;
  final String label;
}

enum NutritionGoal {
  maintain,
  lose,
  gain,
}

class NutritionInput {
  const NutritionInput({
    required this.ageYears,
    required this.sex,
    required this.heightCm,
    required this.weightKg,
    required this.activityLevel,
    required this.goal,
  });

  final int ageYears;
  final BiologicalSex sex;
  final double heightCm;
  final double weightKg;
  final ActivityLevel activityLevel;
  final NutritionGoal goal;
}

class NutritionResult {
  const NutritionResult({
    required this.bmi,
    required this.bmrKcal,
    required this.maintenanceKcal,
    required this.targetKcal,
    required this.proteinGrams,
    required this.carbohydrateGrams,
    required this.fatGrams,
  });

  final double bmi;
  final double bmrKcal;
  final double maintenanceKcal;
  final double targetKcal;
  final double proteinGrams;
  final double carbohydrateGrams;
  final double fatGrams;
}

class NutritionCalculator {
  const NutritionCalculator();

  NutritionResult calculate(NutritionInput input) {
    // 1. Validate input

    if (input.ageYears < 18 || input.ageYears > 100) {
      throw ArgumentError(
        'This calculator supports adults aged 18–100 only.',
      );
    }

    if (!input.heightCm.isFinite ||
        input.heightCm < 100 ||
        input.heightCm > 250) {
      throw ArgumentError(
        'Enter a valid height between 100 and 250 cm.',
      );
    }

    if (!input.weightKg.isFinite ||
        input.weightKg < 25 ||
        input.weightKg > 350) {
      throw ArgumentError(
        'Enter a valid weight between 25 and 350 kg.',
      );
    }

    // 2. Calculate BMI

    final heightInMeters = input.heightCm / 100;

    final bmi = input.weightKg / (heightInMeters * heightInMeters);

    // 3. Calculate BMR using Mifflin-St Jeor equation

    final sexOffset = input.sex == BiologicalSex.male ? 5.0 : -161.0;

    final bmr = (10 * input.weightKg) +
        (6.25 * input.heightCm) -
        (5 * input.ageYears) +
        sexOffset;

    // 4. Calculate maintenance calories

    final maintenance = bmr * input.activityLevel.multiplier;

    // 5. Adjust calories based on goal

    final target = switch (input.goal) {
      NutritionGoal.maintain => maintenance,
      NutritionGoal.lose => maintenance - 300,
      NutritionGoal.gain => maintenance + 250,
    };

    if (!target.isFinite || target <= 0) {
      throw ArgumentError(
        'Unable to calculate a valid calorie target.',
      );
    }

    // 6. Estimate protein from body weight and activity. Adult RDA is
    //    0.8 g/kg/day; athlete guidance commonly gives 1.2–2.0 g/kg/day
    //    (NIH ODS; AND/DoC/ACSM, 2016). The category values between these
    //    reference points are broad app estimates, not exact source cutoffs.

    final proteinPerKg = switch (input.activityLevel) {
      ActivityLevel.sedentary => 0.8,
      ActivityLevel.light => 1.2,
      ActivityLevel.moderate => 1.25,
      ActivityLevel.very => 1.6,
      ActivityLevel.extra => 2.0,
    };

    final proteinGrams = input.weightKg * proteinPerKg;

    final proteinCalories = proteinGrams * 4;

    // 7. Calculate fat: 25% of total calories

    final fatCalories = target * 0.25;

    final fatGrams = fatCalories / 9;

    // 8. Calculate carbohydrates from remaining calories

    final carbohydrateCalories = target - proteinCalories - fatCalories;

    if (carbohydrateCalories <= 0) {
      throw ArgumentError(
        'Calorie target is too low for the calculated macros.',
      );
    }

    final carbohydrateGrams = carbohydrateCalories / 4;

    // 9. Return results

    return NutritionResult(
      bmi: bmi,
      bmrKcal: bmr,
      maintenanceKcal: maintenance,
      targetKcal: target,
      proteinGrams: proteinGrams,
      carbohydrateGrams: carbohydrateGrams,
      fatGrams: fatGrams,
    );
  }
}
