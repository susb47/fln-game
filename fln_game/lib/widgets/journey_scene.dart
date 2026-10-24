import 'dart:math';

import 'package:flutter/material.dart';

import '../data/content.dart';
import 'sound_widgets.dart';
import 'trainer_actor.dart';

/// A level as a journey: the trainer walks along a path through the island's
/// scene, one stop per question, with a goal at the end.
///
/// [position] counts stops passed (0 at the start, [stops] at the goal) and can
/// be fractional while walking. The layers slide at different speeds
/// (parallax): sky slowest, hills, then props, then the path itself.
/// Tapping the scene calls [onTap] (the play screen uses it to skip a walk).
class JourneyScene extends StatelessWidget {
  final SceneDef scene;
  final int stops;
  final Animation<double> position;
  final double height;
  final VoidCallback? onTap;

  const JourneyScene({
    super.key,
    required this.scene,
    required this.stops,
    required this.position,
    this.height = 150,
    this.onTap,
  });

  /// Distance between two stops on the path, in pixels.
  static const spacing = 220.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final h = height;
            final trainerX = w * 0.18;
            final groundTop = h * 0.72;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  AnimatedBuilder(
                    animation: position,
                    builder: (context, _) {
                      final cam = position.value * spacing;
                      return Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _ScenePainter(scene: scene, cam: cam, groundTop: groundTop),
                            ),
                          ),
                          // Far props (clouds and sun) barely move.
                          ..._layer(
                            ['☁️', '☁️', '🌤️'],
                            cam: cam,
                            speed: 0.12,
                            gap: 260,
                            width: w,
                            top: h * 0.04,
                            size: h * 0.15,
                          ),
                          // The island's things, between hills and path.
                          ..._layer(
                            scene.props,
                            cam: cam,
                            speed: 0.55,
                            gap: 120,
                            width: w,
                            top: groundTop - h * 0.27,
                            size: h * 0.22,
                          ),
                          // Stops: done ones show a star, the next ones a flag.
                          for (var i = 1; i <= stops; i++)
                            if (_screenX(i * spacing, cam, 1, trainerX) case final x
                                when x > -60 && x < w + 60)
                              Positioned(
                                left: x - h * 0.11,
                                top: groundTop - h * (i == stops ? 0.24 : 0.2),
                                child: Text(
                                  i == stops
                                      ? scene.goal
                                      : i <= position.value.floor()
                                      ? '⭐'
                                      : '🚩',
                                  style: TextStyle(fontSize: h * (i == stops ? 0.22 : 0.17)),
                                ),
                              ),
                        ],
                      );
                    },
                  ),
                  // The trainer stays in place while the world slides past,
                  // bobbing as if walking.
                  Positioned(
                    left: trainerX - h * 0.25,
                    bottom: h - groundTop - h * 0.06,
                    child: AnimatedBuilder(
                      animation: position,
                      builder: (context, child) {
                        final frac = position.value - position.value.floor();
                        final walking = frac > 0.001 && frac < 0.999;
                        final bob = walking ? -(sin(frac * pi * 6).abs()) * h * 0.05 : 0.0;
                        return Transform.translate(offset: Offset(0, bob), child: child);
                      },
                      child: TrainerActor(key: const ValueKey('trainer_strip'), height: h * 0.62),
                    ),
                  ),
                  // What the trainer says, top right.
                  Positioned(
                    left: trainerX + h * 0.25,
                    right: 8,
                    top: 8,
                    child: const CaptionBubble(showFace: false),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Where a point [worldX] along the path shows on screen.
  static double _screenX(double worldX, double cam, double speed, double trainerX) =>
      trainerX + (worldX - cam) * speed;

  /// One parallax layer of repeating emoji.
  static List<Widget> _layer(
    List<String> items, {
    required double cam,
    required double speed,
    required double gap,
    required double width,
    required double top,
    required double size,
  }) {
    if (items.isEmpty) return const [];
    final shift = cam * speed;
    final first = (shift / gap).floor() - 1;
    final count = (width / gap).ceil() + 3;
    return [
      for (var k = first; k < first + count; k++)
        Positioned(
          left: k * gap - shift + (k.isEven ? 0 : gap * 0.3),
          top: top + (k % 3) * size * 0.08,
          child: Text(items[k % items.length], style: TextStyle(fontSize: size)),
        ),
    ];
  }
}

/// Sky, rolling hills, optional water and the path.
class _ScenePainter extends CustomPainter {
  final SceneDef scene;
  final double cam;
  final double groundTop;

  _ScenePainter({required this.scene, required this.cam, required this.groundTop});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = scene.sky);

    // Two hill ranges, the far one paler and slower.
    void hills(double speed, double baseY, double amp, Color color, double wave) {
      final path = Path()..moveTo(0, h);
      for (double x = 0; x <= w + 8; x += 8) {
        final wx = x + cam * speed;
        path.lineTo(x, baseY - amp * (0.6 + 0.4 * sin(wx / wave) * cos(wx / (wave * 2.3))));
      }
      path
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }

    hills(0.2, groundTop - h * 0.12, h * 0.18, Color.lerp(scene.hills, scene.sky, 0.45)!, 70);
    hills(0.35, groundTop - h * 0.02, h * 0.14, scene.hills, 55);

    var top = groundTop;
    if (scene.water) {
      // A strip of river or sea with moving ripples.
      final waterTop = groundTop - h * 0.02;
      final water = Paint()..color = const Color(0xFF5DADE2);
      canvas.drawRect(Rect.fromLTRB(0, waterTop, w, groundTop + h * 0.1), water);
      final ripple = Paint()
        ..color = Colors.white.withValues(alpha: 0.6)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      const gap = 46.0;
      final shift = (cam * 0.7) % gap;
      for (double x = -shift; x < w; x += gap) {
        canvas.drawLine(
          Offset(x, waterTop + h * 0.05),
          Offset(x + 16, waterTop + h * 0.05),
          ripple,
        );
      }
      top = groundTop + h * 0.1;
    }

    canvas.drawRect(Rect.fromLTRB(0, top, w, h), Paint()..color = scene.ground);
    // Dashed path, moving at full speed.
    final dash = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final y = top + (h - top) * 0.5;
    const gap = 28.0;
    final shift = cam % gap;
    for (double x = -shift; x < w; x += gap) {
      canvas.drawLine(Offset(x, y), Offset(x + 12, y), dash);
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.cam != cam || old.scene != scene;
}
