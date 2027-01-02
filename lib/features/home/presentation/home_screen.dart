import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/neon_components.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _tools = [
    _Tool(
      title: 'Days calculator',
      subtitle: 'Count the days between dates',
      category: 'DATE & TIME',
      route: '/days',
      icon: Icons.calendar_month_rounded,
      accent: Color(0xFF39DCC8),
      tint: Color(0xFF173A43),
    ),
    _Tool(
      title: 'Compass',
      subtitle: 'Find directions',
      category: 'NAVIGATION',
      route: '/compass',
      icon: Icons.explore_rounded,
      accent: Color(0xFF28D7D0),
      tint: Color(0xFF162F43),
    ),
    _Tool(
      title: 'Chandrashtama day',
      subtitle: 'See today and your next period',
      category: 'ASTROLOGY',
      route: '/chandrastama',
      icon: Icons.nights_stay_rounded,
      accent: Color(0xFFC0A5FF),
      tint: Color(0xFF302853),
    ),
    _Tool(
      title: 'BMI calculator',
      subtitle: 'Get a quick BMI estimate',
      category: 'HEALTH',
      route: '/bmi',
      icon: Icons.monitor_weight_rounded,
      accent: Color(0xFFB59BFF),
      tint: Color(0xFF302853),
    ),
    _Tool(
      title: 'Daily nutrition',
      subtitle: 'Explore calories and macros',
      category: 'NUTRITION',
      route: '/nutrition',
      icon: Icons.restaurant_rounded,
      accent: Color(0xFFFFB66E),
      tint: Color(0xFF473323),
    ),
    _Tool(
      title: 'Dice roller',
      subtitle: 'Roll a classic six-sided die',
      category: 'RANDOM & FUN',
      route: '/dice',
      svgAsset: 'assets/icons/dice.svg',
      accent: Color(0xFFFFD27A),
      tint: Color(0xFF473B29),
    ),
    _Tool(
      title: 'Coin toss',
      subtitle: 'Flip a coin and pick a side',
      category: 'RANDOM & FUN',
      route: '/coin-toss',
      svgAsset: 'assets/icons/coin.svg',
      accent: Color(0xFF67DFF0),
      tint: Color(0xFF1C3F53),
    ),
    _Tool(
      title: 'Name wheel',
      subtitle: 'Let the wheel choose someone',
      category: 'RANDOM & FUN',
      route: '/name-wheel',
      svgAsset: 'assets/icons/name_wheel.svg',
      accent: Color(0xFFB59BFF),
      tint: Color(0xFF302853),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned(
            top: -130,
            right: -115,
            child: _AmbientGlow(color: Color(0x304F42FF)),
          ),
          const Positioned(
            top: 350,
            left: -175,
            child: _AmbientGlow(color: Color(0x1F19D6C7)),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
              children: [
                const _TopBar(),
                const SizedBox(height: 20),
                const _HeroCard(),
                const SizedBox(height: 27),
                Row(
                  children: [
                    Text(
                      'PICK A TOOL',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: const Color(0xFFAAB6D2),
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF172344),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        '07 READY',
                        style: TextStyle(
                          color: Color(0xFF8E9DBF),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                for (final tool in _tools) ...[
                  _ToolCard(tool: tool),
                  const SizedBox(height: 11),
                ],
                const SizedBox(height: 4),
                const _OfflineNote(),
                Align(
                  alignment: Alignment.center,
                  child: TextButton.icon(
                    onPressed: () => context.push('/privacy'),
                    icon: const Icon(Icons.shield_outlined, size: 17),
                    label: const Text('Privacy & saved data'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFAEBCE0),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const _UtilKartMark(size: 39),
        const SizedBox(width: 11),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'UTILKART',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'YOUR EVERYDAY TOOLKIT',
              style: TextStyle(
                color: Color(0xFF8292B6),
                fontSize: 8,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.75,
              ),
            ),
          ],
        ),
        const Spacer(),
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFF15213E),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
          ),
          child: const Icon(
            Icons.bolt_rounded,
            color: Color(0xFFFFC66E),
            size: 21,
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 225,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF644DF0), Color(0xFF4768E9), Color(0xFF1BAEAE)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF654CF0).withValues(alpha: 0.25),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -44,
            top: -65,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1), width: 32),
              ),
            ),
          ),
          Positioned(
            right: 22,
            bottom: 18,
            child: Transform.rotate(
              angle: -0.13,
              child: const _HeroMark(),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(22, 22, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HeroEyebrow(),
                Spacer(),
                Text(
                  'Little tools.\nBig help.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 29,
                    height: 1.04,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.9,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Useful answers, right when you need them.',
                  style: TextStyle(
                    color: Color(0xFFE4F5FF),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroEyebrow extends StatelessWidget {
  const _HeroEyebrow();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome_rounded, color: Color(0xFFB9FFF0), size: 13),
          SizedBox(width: 6),
          Text(
            'MADE FOR THE LITTLE THINGS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 8,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMark extends StatelessWidget {
  const _HeroMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        color: const Color(0xFF111A3A).withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.18), blurRadius: 25),
        ],
      ),
      child: const Center(child: _UtilKartMark(size: 62, framed: false)),
    );
  }
}

class _UtilKartMark extends StatelessWidget {
  const _UtilKartMark({required this.size, this.framed = true});

  final double size;
  final bool framed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.29),
        gradient: framed
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF765BFF), Color(0xFF18CFC8)],
              )
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'U',
            style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.69,
              height: 1,
              fontWeight: FontWeight.w900,
              letterSpacing: -size * 0.08,
            ),
          ),
          Positioned(
            top: size * 0.08,
            right: size * 0.07,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: const Color(0xFF6CFFE1),
              size: size * 0.29,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tool {
  const _Tool({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.route,
    this.icon,
    this.svgAsset,
    required this.accent,
    required this.tint,
  });

  final String title;
  final String subtitle;
  final String category;
  final String route;
  final IconData? icon;
  final String? svgAsset;
  final Color accent;
  final Color tint;
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({required this.tool});

  final _Tool tool;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(21),
        onTap: () => context.push(tool.route),
        child: NeonPanel(
          padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: tool.tint,
                  borderRadius: BorderRadius.circular(17),
                  border:
                      Border.all(color: tool.accent.withValues(alpha: 0.22)),
                ),
                child: tool.svgAsset == null
                    ? Icon(tool.icon, color: tool.accent, size: 26)
                    : SvgPicture.asset(
                        tool.svgAsset!,
                        width: 27,
                        height: 27,
                        semanticsLabel: tool.title,
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tool.category,
                      style: TextStyle(
                        color: tool.accent,
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tool.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tool.subtitle,
                      style: const TextStyle(
                        color: Color(0xFF9EACCC),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Icon(Icons.arrow_forward_rounded, color: tool.accent, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfflineNote extends StatelessWidget {
  const _OfflineNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF111B34),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.055)),
      ),
      child: const Row(
        children: [
          Icon(Icons.offline_bolt_rounded, color: Color(0xFF54DDBD), size: 18),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Ready whenever you are. No connection needed.',
              style: TextStyle(color: Color(0xFFAAB6D2), fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmbientGlow extends StatelessWidget {
  const _AmbientGlow({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: 280,
        height: 280,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: color, blurRadius: 100, spreadRadius: 35)
          ],
        ),
      ),
    );
  }
}
