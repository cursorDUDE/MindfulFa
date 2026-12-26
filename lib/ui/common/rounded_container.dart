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

class RoundedContainer extends StatefulWidget {
  /// A Liquid Glass–styled decorated container with specular rim border and
  /// tactile press micro-interaction when [onPressed] is provided.
  const RoundedContainer({
    super.key,
    this.height,
    this.width,
    this.color,
    this.borderRadius,
    this.child,
    this.onPressed,
    this.circularRadius = 20,
    this.margin = EdgeInsets.zero,
    this.padding = EdgeInsets.zero,
    this.alignment = Alignment.center,
  });

  final double? height;
  final double? width;
  final Color? color;
  final double circularRadius;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;
  final Widget? child;
  final VoidCallback? onPressed;
  final AlignmentGeometry alignment;

  @override
  State<RoundedContainer> createState() => _RoundedContainerState();
}

class _RoundedContainerState extends State<RoundedContainer> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final radius = widget.borderRadius ??
        BorderRadius.circular(widget.circularRadius);
    final resolvedRadius = radius.resolve(Directionality.of(context));

    final bgColor = widget.color ??
        (isDark
            ? cs.surfaceContainerHigh.withValues(alpha: 0.72)
            : cs.surfaceContainerLow.withValues(alpha: 0.88));

    final specularBorderColor = isDark
        ? Colors.white.withValues(alpha: 0.085)
        : Colors.white.withValues(alpha: 0.82);

    final subtleShadow = isDark
        ? <BoxShadow>[]
        : <BoxShadow>[
            BoxShadow(
              color: cs.shadow.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ];

    if (widget.onPressed == null) {
      return Container(
        width: widget.width,
        height: widget.height,
        margin: widget.margin,
        padding: widget.padding,
        alignment: widget.alignment,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: resolvedRadius,
          border: Border.all(
            color: specularBorderColor,
            width: 0.9,
          ),
          boxShadow: subtleShadow,
        ),
        child: widget.child,
      );
    }

    return AnimatedScale(
      scale: _isPressed ? 0.985 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: Container(
        height: widget.height,
        width: widget.width,
        margin: widget.margin,
        decoration: BoxDecoration(
          borderRadius: resolvedRadius,
          boxShadow: subtleShadow,
        ),
        child: Material(
          color: bgColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: resolvedRadius,
            side: BorderSide(
              color: specularBorderColor,
              width: 0.9,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onPressed,
            onHighlightChanged: (v) {
              if (_isPressed != v && mounted) {
                setState(() => _isPressed = v);
              }
            },
            splashFactory: InkSparkle.splashFactory,
            splashColor: cs.primary.withValues(alpha: 0.12),
            highlightColor: cs.primary.withValues(alpha: 0.05),
            borderRadius: resolvedRadius,
            child: Padding(
              padding: widget.padding,
              child: Align(
                alignment: widget.alignment,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
