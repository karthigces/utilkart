import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/storage/local_preferences.dart';
import '../../../core/widgets/neon_components.dart';
import '../domain/bmi_calculator.dart';

class BmiScreen extends StatefulWidget {
  const BmiScreen({super.key});

  @override
  State<BmiScreen> createState() => _BmiScreenState();
}

class _BmiScreenState extends State<BmiScreen> {
  final _weightController = TextEditingController(text: '53');
  final _heightController = TextEditingController(text: '164');
  final _calculator = const BmiCalculator();
  BmiResult? _result;
  String? _error;
  bool _hasEditedInputs = false;

  @override
  void initState() {
    super.initState();
    _restoreInputs();
  }

  Future<void> _restoreInputs() async {
    final weight = await LocalPreferences.getString('bmi.weight');
    final height = await LocalPreferences.getString('bmi.height');
    if (!mounted || _hasEditedInputs) return;
    if (weight != null) _weightController.text = weight;
    if (height != null) _heightController.text = height;
  }

  void _saveInput(String key, String value) {
    _hasEditedInputs = true;
    unawaited(LocalPreferences.setString(key, value));
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  void _calculate() {
    final weight = double.tryParse(_weightController.text.trim());
    final height = double.tryParse(_heightController.text.trim());

    if (weight == null || height == null) {
      setState(() {
        _result = null;
        _error = 'Enter valid numeric values.';
      });
      return;
    }

    try {
      final result = _calculator.calculate(weightKg: weight, heightCm: height);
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
    final categoryAccent = switch (_result?.category) {
      'Underweight' => const Color(0xFF7FC8FF),
      'Healthy range' => const Color(0xFF53E0B8),
      'Overweight' => const Color(0xFFFFC36F),
      _ => const Color(0xFFFF8195),
    };

    return NeonPage(
      title: 'BMI calculator',
      subtitle: 'See where your BMI sits on the adult range.',
      icon: Icons.monitor_heart_rounded,
      children: [
        NeonPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFF26335B),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.monitor_weight_rounded,
                        color: Color(0xFF9D8BFF), size: 15),
                    SizedBox(width: 6),
                    Text(
                      'BODY METRICS',
                      style: TextStyle(
                        color: Color(0xFFD2C9FF),
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              NeonInput(
                controller: _weightController,
                label: 'Your weight',
                hint: 'e.g. 53',
                suffix: 'kg',
                icon: Icons.monitor_weight_outlined,
                accent: const Color(0xFF39DCC8),
                onChanged: (value) => _saveInput('bmi.weight', value),
              ),
              const SizedBox(height: 20),
              NeonInput(
                controller: _heightController,
                label: 'Your height',
                hint: 'e.g. 164',
                suffix: 'cm',
                icon: Icons.height_rounded,
                accent: const Color(0xFFB59BFF),
                onChanged: (value) => _saveInput('bmi.height', value),
              ),
              const SizedBox(height: 22),
              NeonPrimaryButton(
                label: 'Calculate my BMI',
                onPressed: _calculate,
                icon: Icons.calculate_rounded,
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
          NeonPanel(
            gradient: const LinearGradient(
              colors: [Color(0xFF26377C), Color(0xFF17495A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            child: Column(
              children: [
                const Text(
                  'YOUR BMI',
                  style: TextStyle(
                    color: Color(0xFFB8C9F0),
                    fontSize: 10,
                    letterSpacing: 1.7,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _result!.value.toStringAsFixed(1),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 54,
                    fontWeight: FontWeight.w900,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 7),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: categoryAccent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    _result!.category,
                    style: TextStyle(
                      color: categoryAccent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                BmiRangeIndicator(bmi: _result!.value),
              ],
            ),
          ),
          const SizedBox(height: 13),
          const Text(
            'Adult BMI categories: underweight below 18.5; healthy range 18.5–24.9; overweight 25–29.9; obesity 30 or above. BMI is a screening measure, not a diagnosis.',
            style:
                TextStyle(color: Color(0xFF8998BA), fontSize: 12, height: 1.4),
          ),
        ],
      ],
    );
  }
}

/// Horizontal BMI gauge with category bands and a live position marker.
/// The displayed scale runs from BMI 15 to 40.
class BmiRangeIndicator extends StatelessWidget {
  const BmiRangeIndicator({required this.bmi, super.key});

  final double bmi;

  static const double _minimum = 15;
  static const double _maximum = 40;
  static const Color _under = Color(0xFFEF596B);
  static const Color _healthy = Color(0xFF25C69A);
  static const Color _over = Color(0xFFFFB547);
  static const Color _obese = Color(0xFFE85D70);

  @override
  Widget build(BuildContext context) {
    final clampedBmi = bmi.clamp(_minimum, _maximum).toDouble();
    final position = (clampedBmi - _minimum) / (_maximum - _minimum);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'BMI RANGE',
              style: TextStyle(
                color: Color(0xFFB8C9F0),
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              '15 – 40+',
              style: TextStyle(color: Color(0xFF91A2C5), fontSize: 10),
            ),
          ],
        ),
        const SizedBox(height: 13),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final markerX = (position * width).clamp(18.0, width - 18.0);
            final bubbleLeft = (markerX - 25).clamp(0.0, width - 50);

            return SizedBox(
              height: 76,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: bubbleLeft,
                    top: 0,
                    child: Container(
                      width: 50,
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(9),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.22),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        bmi.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Color(0xFF111A35),
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: markerX - 1,
                    top: 28,
                    child: Container(
                      width: 2,
                      height: 37,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.4),
                            blurRadius: 5,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 43,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: const Row(
                        children: [
                          Expanded(
                              flex: 14,
                              child: SizedBox(
                                  height: 15,
                                  child: ColoredBox(color: _under))),
                          Expanded(
                              flex: 26,
                              child: SizedBox(
                                  height: 15,
                                  child: ColoredBox(color: _healthy))),
                          Expanded(
                              flex: 20,
                              child: SizedBox(
                                  height: 15, child: ColoredBox(color: _over))),
                          Expanded(
                              flex: 40,
                              child: SizedBox(
                                  height: 15,
                                  child: ColoredBox(color: _obese))),
                        ],
                      ),
                    ),
                  ),
                  const Positioned(
                    left: 0,
                    right: 0,
                    top: 63,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('15',
                            style: TextStyle(
                                color: Color(0xFF91A2C5), fontSize: 9)),
                        Text('18.5',
                            style: TextStyle(
                                color: Color(0xFF91A2C5), fontSize: 9)),
                        Text('25',
                            style: TextStyle(
                                color: Color(0xFF91A2C5), fontSize: 9)),
                        Text('30',
                            style: TextStyle(
                                color: Color(0xFF91A2C5), fontSize: 9)),
                        Text('40+',
                            style: TextStyle(
                                color: Color(0xFF91A2C5), fontSize: 9)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 9),
        const Wrap(
          spacing: 13,
          runSpacing: 9,
          children: [
            _RangeLegend(color: _under, label: 'Underweight'),
            _RangeLegend(color: _healthy, label: 'Healthy'),
            _RangeLegend(color: _over, label: 'Overweight'),
            _RangeLegend(color: _obese, label: 'Obesity'),
          ],
        ),
        if (bmi < _minimum || bmi > _maximum) ...[
          const SizedBox(height: 10),
          Text(
            bmi < _minimum
                ? 'Your BMI is below the displayed scale.'
                : 'Your BMI is above the displayed scale.',
            style: const TextStyle(color: Color(0xFFFFD27A), fontSize: 11),
          ),
        ],
      ],
    );
  }
}

class _RangeLegend extends StatelessWidget {
  const _RangeLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(color: Color(0xFFAAB6D2), fontSize: 10),
        ),
      ],
    );
  }
}
