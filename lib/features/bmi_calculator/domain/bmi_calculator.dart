class BmiResult {
  const BmiResult({required this.value, required this.category});

  final double value;
  final String category;
}

class BmiCalculator {
  const BmiCalculator();

  BmiResult calculate({required double weightKg, required double heightCm}) {
    if (!weightKg.isFinite || weightKg <= 0) {
      throw ArgumentError.value(
          weightKg, 'weightKg', 'Must be positive and finite.');
    }
    if (!heightCm.isFinite || heightCm <= 0) {
      throw ArgumentError.value(
          heightCm, 'heightCm', 'Must be positive and finite.');
    }

    final heightMeters = heightCm / 100;
    final bmi = weightKg / (heightMeters * heightMeters);

    final category = switch (bmi) {
      < 18.5 => 'Underweight',
      < 25 => 'Healthy range',
      < 30 => 'Overweight',
      _ => 'Obesity range',
    };

    return BmiResult(value: bmi, category: category);
  }
}
