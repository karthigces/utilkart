enum BiologicalSex { male, female }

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

enum NutritionGoal { maintain, lose, gain }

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
    if (input.ageYears < 18 || input.ageYears > 100) {
      throw ArgumentError('This MVP supports adults aged 18–100 only.');
    }
    if (!input.heightCm.isFinite ||
        input.heightCm < 100 ||
        input.heightCm > 250) {
      throw ArgumentError('Enter a valid height between 100 and 250 cm.');
    }
    if (!input.weightKg.isFinite ||
        input.weightKg < 25 ||
        input.weightKg > 350) {
      throw ArgumentError('Enter a valid weight between 25 and 350 kg.');
    }

    // Mifflin–St Jeor equation. Sex here is the equation's male/female coefficient.
    final sexOffset = input.sex == BiologicalSex.male ? 5.0 : -161.0;
    final bmr = (10 * input.weightKg) +
        (6.25 * input.heightCm) -
        (5 * input.ageYears) +
        sexOffset;
    final maintenance = bmr * input.activityLevel.multiplier;

    final target = switch (input.goal) {
      NutritionGoal.maintain => maintenance,
      NutritionGoal.lose => maintenance - 300,
      NutritionGoal.gain => maintenance + 250,
    };

    // Starter macro split: 20% protein, 50% carbohydrate, 30% fat.
    // This is a configurable general-purpose split, not a clinical prescription.
    final proteinCalories = target * 0.20;
    final carbohydrateCalories = target * 0.50;
    final fatCalories = target * 0.30;

    return NutritionResult(
      bmi: input.weightKg / ((input.heightCm / 100) * (input.heightCm / 100)),
      bmrKcal: bmr,
      maintenanceKcal: maintenance,
      targetKcal: target,
      proteinGrams: proteinCalories / 4,
      carbohydrateGrams: carbohydrateCalories / 4,
      fatGrams: fatCalories / 9,
    );
  }
}
