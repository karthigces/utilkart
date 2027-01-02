import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/storage/local_preferences.dart';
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
  final Set<String> _editedFields = {};

  @override
  void initState() {
    super.initState();
    _restoreInputs();
  }

  Future<void> _restoreInputs() async {
    final values = await Future.wait<Object?>([
      LocalPreferences.getString('nutrition.age'),
      LocalPreferences.getString('nutrition.height'),
      LocalPreferences.getString('nutrition.weight'),
      LocalPreferences.getInt('nutrition.sex'),
      LocalPreferences.getInt('nutrition.activity'),
      LocalPreferences.getInt('nutrition.goal'),
    ]);
    if (!mounted) return;

    setState(() {
      if (!_editedFields.contains('nutrition.age') && values[0] is String) {
        _age.text = values[0] as String;
      }
      if (!_editedFields.contains('nutrition.height') && values[1] is String) {
        _height.text = values[1] as String;
      }
      if (!_editedFields.contains('nutrition.weight') && values[2] is String) {
        _weight.text = values[2] as String;
      }
      final sex = values[3];
      if (!_editedFields.contains('nutrition.sex') &&
          sex is int &&
          sex >= 0 &&
          sex < BiologicalSex.values.length) {
        _sex = BiologicalSex.values[sex];
      }
      final activity = values[4];
      if (!_editedFields.contains('nutrition.activity') &&
          activity is int &&
          activity >= 0 &&
          activity < ActivityLevel.values.length) {
        _activity = ActivityLevel.values[activity];
      }
      final goal = values[5];
      if (!_editedFields.contains('nutrition.goal') &&
          goal is int &&
          goal >= 0 &&
          goal < NutritionGoal.values.length) {
        _goal = NutritionGoal.values[goal];
      }
    });
  }

  void _saveString(String key, String value) {
    _editedFields.add(key);
    unawaited(LocalPreferences.setString(key, value));
  }

  void _saveInt(String key, int value) {
    _editedFields.add(key);
    unawaited(LocalPreferences.setInt(key, value));
  }

  Future<void> _persistInputs() async {
    _editedFields.addAll([
      'nutrition.age',
      'nutrition.height',
      'nutrition.weight',
      'nutrition.sex',
      'nutrition.activity',
      'nutrition.goal',
    ]);
    await Future.wait<void>([
      LocalPreferences.setString('nutrition.age', _age.text),
      LocalPreferences.setString('nutrition.height', _height.text),
      LocalPreferences.setString('nutrition.weight', _weight.text),
      LocalPreferences.setInt('nutrition.sex', _sex.index),
      LocalPreferences.setInt('nutrition.activity', _activity.index),
      LocalPreferences.setInt('nutrition.goal', _goal.index),
    ]);
  }

  @override
  void dispose() {
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  Future<void> _calculate() async {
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

    await _persistInputs();
    if (!mounted) return;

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
                title: 'YOUR DETAILS',
                icon: Icons.person_outline_rounded,
                accent: Color(0xFFB59BFF),
              ),
              const SizedBox(height: 16),
              NeonInput(
                  controller: _age,
                  label: 'Age',
                  hint: 'e.g. 30',
                  suffix: 'years',
                  icon: Icons.cake_outlined,
                  accent: const Color(0xFFB59BFF),
                  onChanged: (value) => _saveString('nutrition.age', value)),
              const SizedBox(height: 17),
              Row(
                children: [
                  Expanded(
                    child: NeonInput(
                        controller: _height,
                        label: 'Height',
                        hint: '170',
                        suffix: 'cm',
                        icon: Icons.height_rounded,
                        accent: const Color(0xFF67DFF0),
                        onChanged: (value) =>
                            _saveString('nutrition.height', value)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: NeonInput(
                        controller: _weight,
                        label: 'Weight',
                        hint: '70',
                        suffix: 'kg',
                        icon: Icons.monitor_weight_outlined,
                        accent: const Color(0xFFFFB66E),
                        onChanged: (value) =>
                            _saveString('nutrition.weight', value)),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const _FormSectionTitle(
                  title: 'SEX USED BY EQUATION',
                  icon: Icons.accessibility_new_rounded,
                  accent: Color(0xFF67DFF0)),
              const SizedBox(height: 9),
              _ChoiceRow<BiologicalSex>(
                value: _sex,
                options: const [
                  (BiologicalSex.male, 'Male'),
                  (BiologicalSex.female, 'Female'),
                ],
                accent: const Color(0xFF67DFF0),
                onChanged: (value) {
                  setState(() => _sex = value);
                  _saveInt('nutrition.sex', value.index);
                },
              ),
              const SizedBox(height: 18),
              const _FormSectionTitle(
                  title: 'ACTIVITY LEVEL',
                  icon: Icons.directions_run_rounded,
                  accent: Color(0xFF39DCC8)),
              const SizedBox(height: 9),
              DropdownButtonFormField<ActivityLevel>(
                initialValue: _activity,
                dropdownColor: const Color(0xFF172344),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFF0D1730),
                  prefixIcon: const Icon(
                    Icons.directions_run_rounded,
                    color: Color(0xFF39DCC8),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFF2A3960)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFF2A3960)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: Color(0xFF39DCC8),
                      width: 1.5,
                    ),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
                items: ActivityLevel.values
                    .map((item) =>
                        DropdownMenuItem(value: item, child: Text(item.label)))
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _activity = value);
                  _saveInt('nutrition.activity', value.index);
                },
              ),
              const SizedBox(height: 18),
              const _FormSectionTitle(
                  title: 'YOUR GOAL',
                  icon: Icons.flag_outlined,
                  accent: Color(0xFFFFB66E)),
              const SizedBox(height: 9),
              _ChoiceRow<NutritionGoal>(
                value: _goal,
                options: const [
                  (NutritionGoal.lose, 'Lose'),
                  (NutritionGoal.maintain, 'Maintain'),
                  (NutritionGoal.gain, 'Gain'),
                ],
                accent: const Color(0xFFFFB66E),
                onChanged: (value) {
                  setState(() => _goal = value);
                  _saveInt('nutrition.goal', value.index);
                },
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
          'Adult estimates only. Protein is estimated at 0.8–2.0 g/kg/day by activity; sports nutrition guidance for athletes commonly gives 1.2–2.0 g/kg/day (ACSM, 2016; ISSN, 2017). Activity labels are approximate. Not intended for pregnancy, lactation or medical nutrition therapy.',
          style:
              TextStyle(color: Color(0xFF8998BA), fontSize: 11, height: 1.45),
        ),
      ],
    );
  }
}

class _FormSectionTitle extends StatelessWidget {
  const _FormSectionTitle({
    required this.title,
    required this.icon,
    this.accent = const Color(0xFF36D2CC),
  });

  final String title;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 27,
          height: 27,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, color: accent, size: 16),
        ),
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
    this.accent = const Color(0xFF39DCC8),
  });

  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;
  final Color accent;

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
              accent: accent,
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
    required this.accent,
  });

  final T value;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 7),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.16)
              : const Color(0xFF172344),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected ? accent : const Color(0xFF2B3A60),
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
