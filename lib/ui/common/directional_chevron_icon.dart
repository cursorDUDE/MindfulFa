/*
 *
 *  * Copyright (c) 2024 Mindful (https://github.com/akaMrNagar/Mindful)
 *  * Author : Pawan Nagar (https://github.com/akaMrNagar)
 *  *
 *  * This source code is licensed under the GPL-2.0 license license found in the
 *  * LICENSE file in the root directory of this source tree.
 *
 */

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

/// A direction-aware trailing chevron that points right in LTR and left in RTL.
class DirectionalChevronIcon extends StatelessWidget {
  const DirectionalChevronIcon({
    super.key,
    this.filled = false,
    this.size,
    this.color,
  });

  final bool filled;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final IconData iconData = filled
        ? (isRtl
            ? FluentIcons.chevron_left_20_filled
            : FluentIcons.chevron_right_20_filled)
        : (isRtl
            ? FluentIcons.chevron_left_20_regular
            : FluentIcons.chevron_right_20_regular);

    return Icon(
      iconData,
      size: size,
      color: color,
    );
  }
}
