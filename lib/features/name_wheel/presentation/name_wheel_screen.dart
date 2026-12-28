import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/storage/local_preferences.dart';
import '../../../core/widgets/neon_components.dart';

class NameWheelScreen extends StatefulWidget {
  const NameWheelScreen({super.key});

  @override
  State<NameWheelScreen> createState() => _NameWheelScreenState();
}

class _NameWheelScreenState extends State<NameWheelScreen>
    with SingleTickerProviderStateMixin {
  final _random = Random.secure();
  final _namesController = TextEditingController(
    text: 'Alex\nJordan\nTaylor\nSam\nCasey\nMorgan',
  );
  late final AnimationController _controller;
  late final Animation<double> _progress;
  double _wheelAngle = 0;
  double _rotationStart = 0;
  double _rotationDelta = 0;
  String? _winner;
  String? _error;
  bool _isSpinning = false;
  bool _hasEditedNames = false;

  List<String> get _names => _namesController.text
      .split(RegExp(r'[\n,]'))
      .map((name) => name.trim())
      .where((name) => name.isNotEmpty)
      .toList();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2300),
    );
    _progress =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart);
    _restoreNames();
  }

  Future<void> _restoreNames() async {
    final savedNames = await LocalPreferences.getString('nameWheel.names');
    if (!mounted || _hasEditedNames || savedNames == null) return;
    _namesController.text = savedNames;
    setState(() {});
  }

  void _saveNames(String value) {
    _hasEditedNames = true;
    unawaited(LocalPreferences.setString('nameWheel.names', value));
  }

  @override
  void dispose() {
    _controller.dispose();
    _namesController.dispose();
    super.dispose();
  }

  Future<void> _spin() async {
    final names = _names;
    if (names.length < 2) {
      setState(() => _error = 'Add at least two names to spin the wheel.');
      return;
    }

    final winnerIndex = _random.nextInt(names.length);
    final slice = 2 * pi / names.length;
    final centerOfWinner = (winnerIndex * slice) + (slice / 2);
    final currentTurns = _wheelAngle % (2 * pi);
    final alignmentTurn = (-centerOfWinner - currentTurns) % (2 * pi);
    final forwardAlignment = (alignmentTurn + 2 * pi) % (2 * pi);

    setState(() {
      _error = null;
      _winner = null;
      _isSpinning = true;
      _rotationStart = _wheelAngle;
      _rotationDelta = (2 * pi * 5) + forwardAlignment;
    });

    await _controller.forward(from: 0);
    if (!mounted) return;
    setState(() {
      _wheelAngle = _rotationStart + _rotationDelta;
      _winner = names[winnerIndex];
      _isSpinning = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final names = _names;

    return NeonPage(
      title: 'Name wheel',
      subtitle: 'Add your names and let the wheel choose.',
      icon: Icons.groups_rounded,
      children: [
        NeonPanel(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 18),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF30275E), Color(0xFF17364A)],
          ),
          child: Column(
            children: [
              SizedBox(
                width: 286,
                height: 286,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _progress,
                      builder: (context, child) {
                        final angle = _isSpinning
                            ? _rotationStart +
                                (_rotationDelta * _progress.value)
                            : _wheelAngle;
                        return Transform.rotate(angle: angle, child: child);
                      },
                      child: CustomPaint(
                        size: const Size.square(264),
                        painter: _WheelPainter(names: names),
                      ),
                    ),
                    const Positioned(
                      top: 0,
                      child: Icon(
                        Icons.arrow_drop_down_rounded,
                        color: Color(0xFFFFD27A),
                        size: 45,
                        shadows: [
                          Shadow(color: Color(0x99FFD27A), blurRadius: 12),
                        ],
                      ),
                    ),
                    Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFE39B), Color(0xFFFFB85C)],
                        ),
                        border: Border.all(
                            color: const Color(0xFF172344), width: 4),
                        boxShadow: const [
                          BoxShadow(color: Color(0x55201644), blurRadius: 10),
                        ],
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: Color(0xFF282044),
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _isSpinning
                    ? 'PICKING A NAME…'
                    : (_winner == null ? 'WHO’S UP NEXT?' : 'THE WHEEL PICKED'),
                style: const TextStyle(
                  color: Color(0xFFC4B5FF),
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                _winner ?? '${names.length} names on the wheel',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color:
                      _winner == null ? Colors.white : const Color(0xFFFFD27A),
                  fontSize: _winner == null ? 16 : 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 18),
              NeonPrimaryButton(
                label: _isSpinning ? 'Spinning…' : 'Spin the wheel',
                icon: Icons.refresh_rounded,
                onPressed: _isSpinning ? () {} : _spin,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        NeonPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'NAMES ON THE WHEEL',
                      style: TextStyle(
                        color: Color(0xFFAAB6D2),
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  Text(
                    '${names.length}',
                    style: const TextStyle(
                      color: Color(0xFF39DCC8),
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _namesController,
                enabled: !_isSpinning,
                minLines: 3,
                maxLines: 6,
                onChanged: _saveNamesAndRefresh,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.5,
                ),
                decoration: InputDecoration(
                  hintText: 'One name per line',
                  helperText: 'Separate names with a new line or comma.',
                  helperStyle: const TextStyle(color: Color(0xFF8191B4)),
                  filled: true,
                  fillColor: const Color(0xFF0D1730),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFF2C3C64)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFF2C3C64)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: Color(0xFF927DFF),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: const TextStyle(
                    color: Color(0xFFFF8B9A),
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _saveNamesAndRefresh(String value) {
    _saveNames(value);
    setState(() {
      _winner = null;
      _error = null;
    });
  }
}

class _WheelPainter extends CustomPainter {
  const _WheelPainter({required this.names});

  final List<String> names;

  static const _colors = [
    Color(0xFF8D70F6),
    Color(0xFF39C9C4),
    Color(0xFFFFA96B),
    Color(0xFF547BEA),
    Color(0xFFEC7097),
    Color(0xFF43BBD2),
    Color(0xFFB28AF6),
    Color(0xFFE3A94D),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (names.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 3;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final sweep = 2 * pi / names.length;
    final fill = Paint()..style = PaintingStyle.fill;
    final divider = Paint()
      ..color = const Color(0xFF10162F)
      ..strokeWidth = 2.5;

    for (var index = 0; index < names.length; index++) {
      final start = -pi / 2 + index * sweep;
      fill.color = _colors[index % _colors.length];
      canvas.drawArc(rect, start, sweep, true, fill);

      final edge = Offset(
        center.dx + cos(start) * radius,
        center.dy + sin(start) * radius,
      );
      canvas.drawLine(center, edge, divider);

      final safeName = names[index].length > 13
          ? '${names[index].substring(0, 12)}…'
          : names[index];
      final painter = TextPainter(
        text: TextSpan(
          text: safeName,
          style: TextStyle(
            color: Colors.white,
            fontSize: names.length > 8 ? 9 : 11,
            fontWeight: FontWeight.w800,
            shadows: const [Shadow(color: Color(0x66000000), blurRadius: 3)],
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: radius * 0.48);

      final middle = start + sweep / 2;
      final labelRadius = radius * 0.58;
      final labelCenter = Offset(
        center.dx + cos(middle) * labelRadius,
        center.dy + sin(middle) * labelRadius,
      );
      painter.paint(
        canvas,
        Offset(labelCenter.dx - painter.width / 2,
            labelCenter.dy - painter.height / 2),
      );
    }

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = const Color(0xFFFFD27A),
    );
  }

  @override
  bool shouldRepaint(covariant _WheelPainter oldDelegate) {
    if (oldDelegate.names.length != names.length) return true;
    for (var index = 0; index < names.length; index++) {
      if (oldDelegate.names[index] != names[index]) return true;
    }
    return false;
  }
}
