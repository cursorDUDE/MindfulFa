/*
 *
 *  * Copyright (c) 2024 Mindful (https://github.com/akaMrNagar/Mindful)
 *  * Author : Pawan Nagar (https://github.com/akaMrNagar)
 *  *
 *  * This source code is licensed under the GPL-2.0 license license found in the
 *  * LICENSE file in the root directory of this source tree.
 *
 */

import 'package:flutter/material.dart';

class BreathingWidget extends StatefulWidget {
  /// Puts the child widget on top of breathing animating containers in a stack
  const BreathingWidget({
    super.key,
    this.duration = const Duration(milliseconds: 3000),
    this.layers = 6,
    this.dimension = 296,
    this.circularRadius = 296,
    this.curve = Curves.easeOutBack,
    this.animateChild = true,
    required this.child,
  }) : assert(layers > 0);

  final double dimension;
  final double circularRadius;
  final Duration duration;
  final int layers;
  final Widget child;
  final Curve curve;
  final bool animateChild;

  @override
  State<BreathingWidget> createState() => _BreathingWidgetState();
}

class _BreathingWidgetState extends State<BreathingWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: widget.duration);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat();
    }
  }

  @override
  void didUpdateWidget(BreathingWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration != oldWidget.duration) {
      _pulse.duration = widget.duration;
      if (_pulse.isAnimating) _pulse.repeat();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final color = Theme.of(context).colorScheme.primary;
    return Center(
        child: SizedBox.square(
      dimension: widget.dimension,
      child: RepaintBoundary(
          child: AnimatedBuilder(
        animation: _pulse,
        child: FittedBox(child: widget.child),
        builder: (context, child) {
          final value = _pulse.value;
          return Stack(alignment: Alignment.center, children: [
            for (int i = 0; i < (still ? 1 : widget.layers); i++)
              _wave(still ? .52 : (value + i / widget.layers) % 1, color),
            Transform.scale(
                scale: still || !widget.animateChild
                    ? 1
                    : .94 + .06 * (1 - (2 * value - 1).abs()),
                child: child),
          ]);
        },
      )),
    ));
  }

  Widget _wave(double phase, Color color) {
    return Transform.scale(
      scale: widget.curve.transform(phase),
      child: SizedBox.square(
        dimension: widget.dimension,
        child: DecoratedBox(
            decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.circularRadius),
          color: color.withValues(alpha: .15 * (1 - phase)),
        )),
      ),
    );
  }
}
