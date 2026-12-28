import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/storage/local_preferences.dart';
import '../../../core/widgets/neon_components.dart';

class DiceScreen extends StatefulWidget {
  const DiceScreen({super.key});

  @override
  State<DiceScreen> createState() => _DiceScreenState();
}

class _DiceScreenState extends State<DiceScreen>
    with SingleTickerProviderStateMixin {
  final _random = Random.secure();
  late final AnimationController _controller;
  late final Animation<double> _turns;
  int _value = 1;
  int _rolls = 0;
  bool _isRolling = false;
  bool _hasRolled = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
    _turns = Tween<double>(begin: 0, end: 1.15).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _restoreRoll();
  }

  Future<void> _restoreRoll() async {
    final value = await LocalPreferences.getInt('dice.value');
    final rolls = await LocalPreferences.getInt('dice.rolls');
    if (!mounted || _hasRolled) return;
    setState(() {
      if (value != null && value >= 1 && value <= 6) _value = value;
      if (rolls != null && rolls >= 0) _rolls = rolls;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _roll() async {
    if (_isRolling) return;
    _hasRolled = true;
    setState(() {
      _isRolling = true;
      _value = _random.nextInt(6) + 1;
      _rolls++;
    });
    unawaited(LocalPreferences.setInt('dice.value', _value));
    unawaited(LocalPreferences.setInt('dice.rolls', _rolls));
    await _controller.forward(from: 0);
    if (mounted) setState(() => _isRolling = false);
  }

  @override
  Widget build(BuildContext context) {
    return NeonPage(
      title: 'Dice roller',
      subtitle: 'A quick roll for your next decision or game.',
      icon: Icons.casino_rounded,
      children: [
        NeonPanel(
          padding: const EdgeInsets.fromLTRB(20, 25, 20, 22),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF30275E), Color(0xFF17364A)],
          ),
          child: Column(
            children: [
              AnimatedBuilder(
                animation: _turns,
                builder: (context, child) {
                  final pulse = sin(_controller.value * pi);
                  return Transform.rotate(
                    angle: _turns.value * 2 * pi,
                    child: Transform.scale(
                      scale: 1 + (pulse * 0.07),
                      child: child,
                    ),
                  );
                },
                child: _DiceFace(value: _value),
              ),
              const SizedBox(height: 22),
              Text(
                _isRolling
                    ? 'ROLLING…'
                    : (_rolls == 0 ? 'READY TO ROLL' : 'YOU ROLLED'),
                style: const TextStyle(
                  color: Color(0xFFB9B0F8),
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.6,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$_value',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 44,
                  height: 1,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 21),
              NeonPrimaryButton(
                label: _isRolling ? 'Rolling…' : 'Roll the dice',
                icon: Icons.casino_rounded,
                onPressed: _isRolling ? () {} : _roll,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        NeonPanel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              const Icon(Icons.history_rounded,
                  color: Color(0xFFFFD27A), size: 19),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Saved roll count',
                  style: TextStyle(
                    color: Color(0xFFAAB6D2),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$_rolls',
                style: const TextStyle(
                  color: Color(0xFFFFD27A),
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DiceFace extends StatelessWidget {
  const _DiceFace({required this.value});

  final int value;

  static const _pipSpots = <int, List<Alignment>>{
    1: [Alignment.center],
    2: [Alignment.topLeft, Alignment.bottomRight],
    3: [Alignment.topLeft, Alignment.center, Alignment.bottomRight],
    4: [
      Alignment.topLeft,
      Alignment.topRight,
      Alignment.bottomLeft,
      Alignment.bottomRight,
    ],
    5: [
      Alignment.topLeft,
      Alignment.topRight,
      Alignment.center,
      Alignment.bottomLeft,
      Alignment.bottomRight,
    ],
    6: [
      Alignment.topLeft,
      Alignment.centerLeft,
      Alignment.bottomLeft,
      Alignment.topRight,
      Alignment.centerRight,
      Alignment.bottomRight,
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 142,
      height: 142,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFE39B), Color(0xFFFFB85C)],
        ),
        border:
            Border.all(color: Colors.white.withValues(alpha: 0.65), width: 2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFB85C).withValues(alpha: 0.25),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          for (final alignment in _pipSpots[value]!)
            Align(
              alignment: alignment,
              child: Container(
                width: 19,
                height: 19,
                margin: const EdgeInsets.all(25),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFF292046), Color(0xFF514078)],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
