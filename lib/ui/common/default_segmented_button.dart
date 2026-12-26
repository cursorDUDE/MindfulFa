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
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

class DefaultSegmentedButton<T> extends StatelessWidget {
  const DefaultSegmentedButton({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.segments,
  });

  final T selected;
  final ValueChanged<T> onChanged;
  final List<SegmentItem<T>> segments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final selectedIndex = segments
        .indexWhere((e) => e.value == selected)
        .clamp(0, segments.length - 1);

    final hasBothIconAndLabel =
        segments.any((e) => e.icon != null && e.label != null);

    return GlassSegmentedControl(
      useOwnLayer: true,
      height: hasBothIconAndLabel ? 52 : 42,
      selectedIndex: selectedIndex,
      onSegmentSelected: (index) => onChanged(segments[index].value),
      activeSelectedColor: cs.primary,
      backgroundColor: isDark
          ? cs.surfaceContainerHighest.withValues(alpha: 0.45)
          : cs.surfaceContainerHighest.withValues(alpha: 0.65),
      indicatorColor: isDark
          ? cs.primaryContainer.withValues(alpha: 0.65)
          : Colors.white.withValues(alpha: 0.90),
      selectedTextStyle: TextStyle(
        fontFamily: 'Vazirmatn',
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: isDark ? cs.onPrimaryContainer : cs.primary,
      ),
      unselectedTextStyle: TextStyle(
        fontFamily: 'Vazirmatn',
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: cs.onSurfaceVariant,
      ),
      segments: segments
          .map(
            (e) => GlassSegment(
              id: e.value,
              label: e.label,
              icon: e.icon != null
                  ? Icon(
                      selected == e.value && e.filledIcon != null
                          ? e.filledIcon
                          : e.icon,
                      size: 18,
                    )
                  : null,
            ),
          )
          .toList(),
    );
  }
}

class SegmentItem<T> {
  const SegmentItem({
    required this.value,
    this.label,
    this.icon,
    this.filledIcon,
  });

  /// Value used to identify the segment.
  final T value;

  /// Optional icon displayed in the segment.
  final IconData? icon;

  /// Optional icon displayed in the segment.
  final IconData? filledIcon;

  /// Optional label displayed in the segment.
  final String? label;
}
