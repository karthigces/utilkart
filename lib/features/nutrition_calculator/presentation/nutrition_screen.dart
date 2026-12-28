import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/neon_components.dart';
import '../domain/nutrition_calculator.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  final _age = TextEditingController(text: '30');
  final _height = TextEditingController(text: '170');
  final _weight = TextEditingController(text: '70');
  BiologicalSex _sex = BiologicalSex.male;
  ActivityLevel _activity = ActivityLevel.moderate;
  NutritionGoal _goal = NutritionGoal.maintain;
  NutritionResult? _result;
  String? _error;

  @override
  void dispose() {
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  void _calculate() {
    final age = int.tryParse(_age.text.trim());
    final height = double.tryParse(_height.text.trim());
    final weight = double.tryParse(_weight.text.trim());
    if (age == null || height == null || weight == null) {
      setState(() {
        _result = null;
        _error = 'Please enter valid age, height and weight.';
      });
      return;
    }

    try {
      final result = const NutritionCalculator().calculate(
        NutritionInput(
          ageYears: age,
          sex: _sex,
          heightCm: height,
          weightKg: weight,
          activityLevel: _activity,
          goal: _goal,
        ),
      );
      setState(() {
        _result = result;
        _error = null;
      });
    } on ArgumentError catch (error) {
      setState(() {
        _result = null;
        _error = error.message?.toString() ?? 'Check your inputs.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return NeonPage(
      title: 'Daily nutrition',
      subtitle: 'Get an estimate tailored to your body and goal.',
      icon: Icons.restaurant_menu_rounded,
      children: [
        NeonPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _FormSectionTitle(
                  title: 'YOUR DETAILS', icon: Icons.person_outline_rounded),
              const SizedBox(height: 16),
              NeonInput(
                  controller: _age,
                  label: 'Age',
                  hint: 'e.g. 30',
                  suffix: 'years'),
              const SizedBox(height: 17),
              Row(
                children: [
                  Expanded(
                    child: NeonInput(
                        controller: _height,
                        label: 'Height',
                        hint: '170',
                        suffix: 'cm'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: NeonInput(
                        controller: _weight,
                        label: 'Weight',
                        hint: '70',
                        suffix: 'kg'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const _FormSectionTitle(
                  title: 'SEX USED BY EQUATION',
                  icon: Icons.accessibility_new_rounded),
              const SizedBox(height: 9),
              _ChoiceRow<BiologicalSex>(
                value: _sex,
                options: const [
                  (BiologicalSex.male, 'Male'),
                  (BiologicalSex.female, 'Female'),
                ],
                onChanged: (value) => setState(() => _sex = value),
              ),
              const SizedBox(height: 18),
              const _FormSectionTitle(
                  title: 'ACTIVITY LEVEL', icon: Icons.directions_run_rounded),
              const SizedBox(height: 9),
              DropdownButtonFormField<ActivityLevel>(
                initialValue: _activity,
                dropdownColor: const Color(0xFF172344),
                decoration: const InputDecoration(),
                style: const TextStyle(color: Colors.white),
                items: ActivityLevel.values
                    .map((item) =>
                        DropdownMenuItem(value: item, child: Text(item.label)))
                    .toList(),
                onChanged: (value) =>
                    setState(() => _activity = value ?? _activity),
              ),
              const SizedBox(height: 18),
              const _FormSectionTitle(
                  title: 'YOUR GOAL', icon: Icons.flag_outlined),
              const SizedBox(height: 9),
              _ChoiceRow<NutritionGoal>(
                value: _goal,
                options: const [
                  (NutritionGoal.lose, 'Lose'),
                  (NutritionGoal.maintain, 'Maintain'),
                  (NutritionGoal.gain, 'Gain'),
                ],
                onChanged: (value) => setState(() => _goal = value),
              ),
              const SizedBox(height: 22),
              NeonPrimaryButton(
                label: 'Calculate my requirements',
                icon: Icons.auto_awesome_rounded,
                onPressed: _calculate,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Color(0xFFFF8B9A))),
              ],
            ],
          ),
        ),
        if (_result != null) ...[
          const SizedBox(height: 18),
          _NutritionResults(result: _result!),
        ],
        const SizedBox(height: 14),
        const Text(
          'Adult estimates only. This version estimates energy and macronutrients, not micronutrient RDAs. Not intended for pregnancy, lactation or medical nutrition therapy.',
          style:
              TextStyle(color: Color(0xFF8998BA), fontSize: 11, height: 1.45),
        ),
      ],
    );
  }
}

class _FormSectionTitle extends StatelessWidget {
  const _FormSectionTitle({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF36D2CC), size: 17),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFFAAB7D5),
            fontSize: 10,
            letterSpacing: 1.15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _ChoiceRow<T> extends StatelessWidget {
  const _ChoiceRow({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < options.length; index++) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: _ChoiceChip<T>(
              value: options[index].$1,
              label: options[index].$2,
              selected: value == options[index].$1,
              onTap: () => onChanged(options[index].$1),
            ),
          ),
        ],
      ],
    );
  }
}

class _ChoiceChip<T> extends StatelessWidget {
  const _ChoiceChip({
    required this.value,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final T value;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF293D75) : const Color(0xFF172344),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected ? const Color(0xFF37CFC9) : const Color(0xFF2B3A60),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : const Color(0xFF9EACCC),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _NutritionResults extends StatelessWidget {
  const _NutritionResults({required this.result});

  final NutritionResult result;

  @override
  Widget build(BuildContext context) {
    return NeonPanel(
      gradient: const LinearGradient(
        colors: [Color(0xFF253A7D), Color(0xFF173F59)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YOUR DAILY ESTIMATE',
            style: TextStyle(
              color: Color(0xFFB7C8F2),
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${result.targetKcal.round()}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 48,
              height: 1.05,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Text('kcal per day',
              style: TextStyle(color: Color(0xFFB7C8F2))),
          const Divider(color: Color(0xFF52628D), height: 28),
          NeonResultRow(
              label: 'Basal metabolic rate',
              value: '${result.bmrKcal.round()} kcal'),
          NeonResultRow(
              label: 'Maintenance calories',
              value: '${result.maintenanceKcal.round()} kcal'),
          const Divider(color: Color(0xFF52628D), height: 22),
          const Text(
            'MACRONUTRIENT BREAKDOWN',
            style: TextStyle(
              color: Color(0xFFB7C8F2),
              fontSize: 10,
              letterSpacing: 1.3,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          const _MacroSplitBar(),
          const SizedBox(height: 8),
          NeonResultRow(
              label: 'Protein', value: '${result.proteinGrams.round()} g'),
          NeonResultRow(
              label: 'Carbohydrates',
              value: '${result.carbohydrateGrams.round()} g'),
          NeonResultRow(label: 'Fat', value: '${result.fatGrams.round()} g'),
        ],
      ),
    );
  }
}

class _MacroSplitBar extends StatelessWidget {
  const _MacroSplitBar();

  static const _protein = Color(0xFFB59BFF);
  static const _carbohydrate = Color(0xFF39DCC8);
  static const _fat = Color(0xFFFFB66E);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: const Row(
            children: [
              Expanded(
                flex: 20,
                child: SizedBox(height: 10, child: ColoredBox(color: _protein)),
              ),
              Expanded(
                flex: 50,
                child: SizedBox(
                    height: 10, child: ColoredBox(color: _carbohydrate)),
              ),
              Expanded(
                flex: 30,
                child: SizedBox(height: 10, child: ColoredBox(color: _fat)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _MacroLegend(color: _protein, label: 'PROTEIN 20%'),
            _MacroLegend(color: _carbohydrate, label: 'CARBS 50%'),
            _MacroLegend(color: _fat, label: 'FAT 30%'),
          ],
        ),
      ],
    );
  }
}

class _MacroLegend extends StatelessWidget {
  const _MacroLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFBAC7E0),
            fontSize: 8,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}
