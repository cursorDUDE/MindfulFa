// MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
//
// This source code is licensed under the GPL-2.0 license found in the
// LICENSE file in the root directory of this source tree.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mindful/models/pomodoro_models.dart';
import 'package:mindful/ui/screens/pomodoro/pomodoro_style.dart';

/// Glowing progress ring with the remaining time inside.
class PomodoroRing extends StatelessWidget {
  const PomodoroRing({
    super.key,
    required this.progress,
    required this.colors,
    required this.time,
    required this.caption,
    this.size = 260,
  });

  /// Part of the ring that is filled, 0..1.
  final double progress;
  final List<Color> colors;
  final String time;
  final String caption;
  final double size;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: '$caption $time',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: progress.clamp(0.0, 1.0)),
          duration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 600),
          curve: Curves.easeOut,
          builder: (context, value, child) => CustomPaint(
            painter: _RingPainter(value, colors),
            child: child,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🍅', style: TextStyle(fontSize: 26)),
                SizedBox(
                  width: size * 0.68,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      time,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: size * 0.21,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                        // Persian digits look broken at tabular widths
                        fontFeatures: context.isPersianUi
                            ? null
                            : const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                Text(
                  caption,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 14,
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

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress, this.colors);

  final double progress;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 16.0;
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - stroke;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Soft halo behind the dial
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            colors.first.withValues(alpha: 0.18),
            colors.first.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    // Minute ticks
    final tick = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 60; i++) {
      final angle = i * math.pi / 30;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + direction * (radius - 20),
        center + direction * (radius - (i % 5 == 0 ? 28 : 24)),
        tick,
      );
    }

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = Colors.white.withValues(alpha: 0.10),
    );

    if (progress <= 0) return;
    final sweep = math.pi * 2 * progress;
    const start = -math.pi / 2;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: [colors.first, colors.last, colors.first],
        transform: const GradientRotation(start),
      ).createShader(rect);

    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = colors.last.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawArc(rect, start, sweep, false, arc);

    final angle = start + sweep;
    final knob = center + Offset(math.cos(angle), math.sin(angle)) * radius;
    canvas.drawCircle(knob, stroke * 0.62, Paint()..color = Colors.white);
    canvas.drawCircle(knob, stroke * 0.3, Paint()..color = colors.last);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.colors != colors;
}

/// The whole session as proportional blocks, optionally with a position marker.
class PomodoroTimelineBar extends StatelessWidget {
  const PomodoroTimelineBar({
    super.key,
    required this.segments,
    this.currentIndex,
    this.currentProgress = 0,
  });

  final List<PomodoroSegment> segments;
  final int? currentIndex;

  /// Elapsed part of the current segment, 0..1.
  final double currentProgress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 18,
      child: Row(
        children: [
          for (var i = 0; i < segments.length; i++)
            Expanded(
              flex: segments[i].duration.inMinutes.clamp(1, 1000),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: _block(i),
              ),
            ),
        ],
      ),
    );
  }

  Widget _block(int i) {
    final colors = PomodoroColors.accent(segments[i].phase);
    final current = currentIndex;
    final done = current != null && i < current;
    final active = i == current;
    final alpha = current == null || done ? 1.0 : 0.32;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: active ? 18 : 10,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: colors.first.withValues(alpha: active ? 0.32 : alpha),
      ),
      child: active
          ? FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: currentProgress.clamp(0.0, 1.0),
              child: ColoredBox(color: colors.first),
            )
          : null,
    );
  }
}
