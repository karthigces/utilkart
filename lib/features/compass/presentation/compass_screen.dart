import 'dart:math' as math;
import 'package:flutter_compass/flutter_compass.dart';
import 'package:material_ui/material_ui.dart';

class CompassScreen extends StatelessWidget {
  const CompassScreen({super.key});

  String getDirection(double heading) {
    const directions = [
      'N',
      'NE',
      'E',
      'SE',
      'S',
      'SW',
      'W',
      'NW',
    ];

    return directions[((heading + 22.5) ~/ 45) % 8];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080D22),
      appBar: AppBar(
        title: const Text('Compass'),
        backgroundColor: const Color(0xFF080D22),
      ),
      body: StreamBuilder<CompassEvent>(
        stream: FlutterCompass.events,
        builder: (context, snapshot) {
          final heading = snapshot.data?.heading;

          if (heading == null) {
            return const Center(
              child: Text(
                'Compass sensor not available',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${heading.toStringAsFixed(0)}°',
                  style: const TextStyle(
                    color: Color(0xFF28D7D0),
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  getDirection(heading),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: 280,
                  height: 280,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF111A35),
                          border: Border.all(
                            color: const Color(0xFF28D7D0),
                            width: 3,
                          ),
                        ),
                      ),
                      Transform.rotate(
                        angle: -heading * math.pi / 180,
                        child: CustomPaint(
                          size: const Size(250, 250),
                          painter: CompassPainter(),
                        ),
                      ),
                      const Positioned(
                        top: 5,
                        child: Icon(
                          Icons.navigation,
                          color: Color(0xFF28D7D0),
                          size: 30,
                        ),
                      ),
                      const Icon(
                        Icons.circle,
                        color: Colors.white,
                        size: 14,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 35),
                const Text(
                  'Hold your phone flat for better readings',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class CompassPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final textStyle = const TextStyle(
      color: Colors.white,
      fontSize: 18,
      fontWeight: FontWeight.bold,
    );

    const labels = [
      'N',
      'NE',
      'E',
      'SE',
      'S',
      'SW',
      'W',
      'NW',
    ];

    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;

      final position = Offset(
        center.dx + math.sin(angle) * (radius - 28),
        center.dy - math.cos(angle) * (radius - 28),
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            color: i == 0 ? const Color(0xFF28D7D0) : Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        position -
            Offset(
              textPainter.width / 2,
              textPainter.height / 2,
            ),
      );
    }

    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 2;

      final position = Offset(
        center.dx + math.sin(angle) * (radius - 28),
        center.dy - math.cos(angle) * (radius - 28),
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: textStyle.copyWith(
            color: i == 0 ? const Color(0xFF28D7D0) : Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        position -
            Offset(
              textPainter.width / 2,
              textPainter.height / 2,
            ),
      );
    }
    final tickPaint = Paint()
      ..color = Colors.white38
      ..strokeWidth = 1.5;

    for (int i = 0; i < 72; i++) {
      final angle = i * math.pi / 36;

      final outer = Offset(
        center.dx + math.sin(angle) * (radius - 8),
        center.dy - math.cos(angle) * (radius - 8),
      );

      final tickLength = i % 9 == 0 ? 20.0 : 10.0;

      final inner = Offset(
        center.dx + math.sin(angle) * (radius - 8 - tickLength),
        center.dy - math.cos(angle) * (radius - 8 - tickLength),
      );

      canvas.drawLine(inner, outer, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
