/*
 *
 *  * Copyright (c) 2024 Mindful (https://github.com/akaMrNagar/Mindful)
 *  * Author : Pawan Nagar (https://github.com/akaMrNagar)
 *  *
 *  * This source code is licensed under the GPL-2.0 license license found in the
 *  * LICENSE file in the root directory of this source tree.
 *
 */

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:mindful/core/extensions/ext_num.dart';
import 'package:mindful/config/app_constants.dart';
import 'package:mindful/ui/common/content_section_header.dart';
import 'package:mindful/ui/common/sliver_tabs_bottom_padding.dart';

/// Opens a frosted Liquid Glass modal bottom sheet with the passed sliver body
///
/// [initialSize] should be between 0-1
Future<void> showDefaultBottomSheet({
  required BuildContext context,
  required Widget sliverBody,
  EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 12),
  Widget? header,
  String? headerTitle,
  double initialSize = 0.5,
}) async =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      backgroundColor: Colors.transparent,
      elevation: 0,
      sheetAnimationStyle: AnimationStyle(
        duration: AppConstants.defaultAnimDuration,
        curve: Curves.easeOutCubic,
        reverseDuration: AppConstants.defaultAnimDuration,
        reverseCurve: Curves.easeInCubic,
      ),
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final cs = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;
        final glassSurface = isDark
            ? cs.surfaceContainerHigh.withValues(alpha: 0.84)
            : cs.surfaceContainerLowest.withValues(alpha: 0.88);
        final rimColor = isDark
            ? Colors.white.withValues(alpha: 0.14)
            : Colors.white.withValues(alpha: 0.82);

        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              decoration: BoxDecoration(
                color: glassSurface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(30)),
                border: Border(
                  top: BorderSide(color: rimColor, width: 1.0),
                  left: BorderSide(color: rimColor, width: 0.6),
                  right: BorderSide(color: rimColor, width: 0.6),
                ),
              ),
              child: DraggableScrollableSheet(
                expand: false,
                initialChildSize: initialSize,
                builder: (context, scrollController) => Padding(
                  padding: padding,
                  child: Column(
                    children: [
                      /// Header
                      headerTitle != null
                          ? ContentSectionHeader(
                              title: headerTitle,
                              padding: const EdgeInsets.only(bottom: 12),
                            )
                          : header ?? 0.vBox,

                      /// Body
                      Expanded(
                        child: CustomScrollView(
                          controller: scrollController,
                          slivers: [
                            sliverBody,
                            const SliverTabsBottomPadding(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
