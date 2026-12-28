import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/storage/local_preferences.dart';
import '../../../core/widgets/neon_components.dart';

class CoinTossScreen extends StatefulWidget {
  const CoinTossScreen({super.key});

  @override
  State<CoinTossScreen> createState() => _CoinTossScreenState();
}

class _CoinTossScreenState extends State<CoinTossScreen>
    with SingleTickerProviderStateMixin {
  final _random = Random.secure();
  late final AnimationController _controller;
  late final Animation<double> _flip;
  bool _isHeads = true;
  bool _isTossing = false;
  int _tosses = 0;
  bool _hasTossed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 760),
    );
    _flip = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);
    _restoreToss();
  }

  Future<void> _restoreToss() async {
    final side = await LocalPreferences.getInt('coin.side');
    final tosses = await LocalPreferences.getInt('coin.tosses');
    if (!mounted || _hasTossed) return;
    setState(() {
      if (side != null) _isHeads = side == 1;
      if (tosses != null && tosses >= 0) _tosses = tosses;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _toss() async {
    if (_isTossing) return;
    _hasTossed = true;
    setState(() {
      _isTossing = true;
      _isHeads = _random.nextBool();
      _tosses++;
    });
    unawaited(LocalPreferences.setInt('coin.side', _isHeads ? 1 : 0));
    unawaited(LocalPreferences.setInt('coin.tosses', _tosses));
    await _controller.forward(from: 0);
    if (mounted) setState(() => _isTossing = false);
  }

  @override
  Widget build(BuildContext context) {
    final resultColor =
        _isHeads ? const Color(0xFFFFD27A) : const Color(0xFF67DFF0);

    return NeonPage(
      title: 'Coin toss',
      subtitle: 'Let a quick flip make the call.',
      icon: Icons.paid_rounded,
      children: [
        NeonPanel(
          padding: const EdgeInsets.fromLTRB(20, 25, 20, 22),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF4B315B), Color(0xFF1B3850)],
          ),
          child: Column(
            children: [
              AnimatedBuilder(
                animation: _flip,
                builder: (context, child) {
                  final angle = _flip.value * 6 * pi;
                  final showingBack = cos(angle) < 0;
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(angle),
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(showingBack ? pi : 0),
                      child: _CoinFace(
                        isHeads: showingBack ? !_isHeads : _isHeads,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 21),
              Text(
                _isTossing
                    ? 'IN THE AIR…'
                    : (_tosses == 0 ? 'READY TO FLIP' : 'IT LANDED ON'),
                style: const TextStyle(
                  color: Color(0xFFC4B0D6),
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.6,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                _tosses == 0
                    ? 'Heads or tails?'
                    : (_isHeads ? 'Heads' : 'Tails'),
                style: TextStyle(
                  color: resultColor,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 19),
              NeonPrimaryButton(
                label: _isTossing ? 'Flipping…' : 'Toss the coin',
                icon: Icons.flip_rounded,
                onPressed: _isTossing ? () {} : _toss,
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
                  color: Color(0xFF67DFF0), size: 19),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Saved toss count',
                  style: TextStyle(
                    color: Color(0xFFAAB6D2),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$_tosses',
                style: const TextStyle(
                  color: Color(0xFF67DFF0),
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

class _CoinFace extends StatelessWidget {
  const _CoinFace({required this.isHeads});

  final bool isHeads;

  @override
  Widget build(BuildContext context) {
    final accent = isHeads ? const Color(0xFFFFD27A) : const Color(0xFF67DFF0);
    final dark = isHeads ? const Color(0xFF63462C) : const Color(0xFF21506A);

    return Container(
      width: 154,
      height: 154,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accent, dark],
        ),
        border:
            Border.all(color: Colors.white.withValues(alpha: 0.72), width: 2),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.24),
            blurRadius: 27,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
                color: Colors.white.withValues(alpha: 0.36), width: 1.5),
            color: dark.withValues(alpha: 0.42),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isHeads ? Icons.star_rounded : Icons.change_history_rounded,
                  color: accent,
                  size: 44,
                ),
                const SizedBox(height: 2),
                Text(
                  isHeads ? 'HEADS' : 'TAILS',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
