import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:provider/provider.dart';

import '../services/settings_store.dart';

class QiblaScreen extends StatelessWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<SettingsStore>();
    final s = store.settings;
    final coords = Coordinates(s.latitude, s.longitude);
    final qiblaDir = Qibla(coords).direction;
    final isRtl = s.isRtl;

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/mosque_bg.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: const Color(0xFF0B1220)),
          ),
          Container(color: Colors.black.withValues(alpha: 0.65)),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    s.tr('qibla_title'),
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: StreamBuilder<CompassEvent>(
                      stream: FlutterCompass.events,
                      builder: (context, snapshot) {
                        final heading = snapshot.data?.heading;
                        if (heading == null) {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const CircularProgressIndicator(color: Colors.white),
                              const SizedBox(height: 16),
                              Text(
                                'جارٍ تحميل البوصلة…',
                                style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                              ),
                            ],
                          );
                        }

                        // Compute angle difference (device heading vs qibla bearing)
                        double diff = ((qiblaDir - heading) % 360 + 360) % 360;
                        if (diff > 180) diff -= 360;
                        final isAligned = diff.abs() <= 8;
                        final arrowColor = isAligned ? const Color(0xFF4CAF50) : Colors.red;

                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 300,
                              height: 300,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Rotating compass dial (keeps N at geographic north)
                                  Transform.rotate(
                                    angle: -heading * math.pi / 180,
                                    child: CustomPaint(
                                      size: const Size(300, 300),
                                      painter: _CompassDialPainter(qiblaDir: qiblaDir),
                                    ),
                                  ),
                                  // Fixed arrow (always points up = device facing direction)
                                  CustomPaint(
                                    size: const Size(300, 300),
                                    painter: _ArrowPainter(color: arrowColor),
                                  ),
                                  // Center circle
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: isAligned ? const Color(0xFF4CAF50) : Colors.red,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: (isAligned ? Colors.green : Colors.red).withValues(alpha: 0.6),
                                          blurRadius: 12,
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      Icons.mosque_outlined,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 400),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              decoration: BoxDecoration(
                                color: (isAligned ? Colors.green : Colors.red).withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: (isAligned ? Colors.green : Colors.red).withValues(alpha: 0.5),
                                ),
                              ),
                              child: Text(
                                isAligned ? s.tr('aligned') : s.tr('not_aligned'),
                                style: TextStyle(
                                  color: isAligned ? Colors.greenAccent : Colors.redAccent,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${s.tr('qibla_angle')}: ${qiblaDir.toStringAsFixed(1)}°',
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
                            ),
                            Text(
                              'الجهاز: ${heading.toStringAsFixed(1)}°',
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.45), fontSize: 12),
                            ),
                          ],
                        );
                      },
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

/// Draws the compass dial (rotates with device heading).
/// North is always at the top of the canvas.
class _CompassDialPainter extends CustomPainter {
  const _CompassDialPainter({required this.qiblaDir});
  final double qiblaDir;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 6;

    // Outer ring
    final ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(c, r, ringPaint);

    // Background circle
    final bgPaint = Paint()..color = Colors.white.withValues(alpha: 0.06);
    canvas.drawCircle(c, r, bgPaint);

    // Degree ticks
    for (var i = 0; i < 360; i++) {
      final angle = i * math.pi / 180;
      final isMajor = i % 30 == 0;
      final isMed = i % 10 == 0;
      final tickLen = isMajor ? 20.0 : (isMed ? 12.0 : 6.0);
      final tickPaint = Paint()
        ..color = isMajor
            ? Colors.white.withValues(alpha: 0.9)
            : Colors.white.withValues(alpha: isMed ? 0.55 : 0.25)
        ..strokeWidth = isMajor ? 2 : 1;

      final outer = Offset(c.dx + r * math.sin(angle), c.dy - r * math.cos(angle));
      final inner = Offset(
        c.dx + (r - tickLen) * math.sin(angle),
        c.dy - (r - tickLen) * math.cos(angle),
      );
      canvas.drawLine(outer, inner, tickPaint);

      // Cardinal labels
      if (isMajor) {
        const cardinals = {0: 'N', 90: 'E', 180: 'S', 270: 'W'};
        if (cardinals.containsKey(i)) {
          final textPainter = TextPainter(
            text: TextSpan(
              text: cardinals[i],
              style: TextStyle(
                color: i == 0 ? Colors.red : Colors.white.withValues(alpha: 0.85),
                fontSize: i == 0 ? 15 : 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          final labelR = r - 32;
          final lx = c.dx + labelR * math.sin(angle) - textPainter.width / 2;
          final ly = c.dy - labelR * math.cos(angle) - textPainter.height / 2;
          textPainter.paint(canvas, Offset(lx, ly));
        } else {
          // Degree numbers every 30°
          final textPainter = TextPainter(
            text: TextSpan(
              text: '$i°',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.45), fontSize: 9),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          final labelR = r - 30;
          final lx = c.dx + labelR * math.sin(angle) - textPainter.width / 2;
          final ly = c.dy - labelR * math.cos(angle) - textPainter.height / 2;
          textPainter.paint(canvas, Offset(lx, ly));
        }
      }
    }

    // Qibla direction marker (green triangle on the dial)
    final qa = qiblaDir * math.pi / 180;
    final qr = r - 10;
    final qPt = Offset(c.dx + qr * math.sin(qa), c.dy - qr * math.cos(qa));
    final qiblaPath = Path()
      ..moveTo(qPt.dx, qPt.dy)
      ..lineTo(
        qPt.dx - 8 * math.cos(qa),
        qPt.dy - 8 * math.sin(qa),
      )
      ..lineTo(
        qPt.dx + 8 * math.cos(qa),
        qPt.dy + 8 * math.sin(qa),
      )
      ..close();
    canvas.drawPath(qiblaPath, Paint()..color = const Color(0xFF4CAF50));
  }

  @override
  bool shouldRepaint(_CompassDialPainter old) => old.qiblaDir != qiblaDir;
}

/// Fixed arrow that always points upward (= direction device is facing).
class _ArrowPainter extends CustomPainter {
  const _ArrowPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final arrowLen = size.height / 2 - 36;

    // Tip
    final tip = Offset(c.dx, c.dy - arrowLen);
    final base = Offset(c.dx, c.dy + arrowLen * 0.3);

    final paint = Paint()
      ..color = color
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    // Shaft
    canvas.drawLine(base, tip, paint);

    // Arrowhead
    final headLen = 22.0;
    final headAngle = 0.4; // radians
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(
        tip.dx - headLen * math.sin(headAngle),
        tip.dy + headLen * math.cos(headAngle),
      )
      ..lineTo(
        tip.dx + headLen * math.sin(headAngle),
        tip.dy + headLen * math.cos(headAngle),
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => old.color != color;
}
