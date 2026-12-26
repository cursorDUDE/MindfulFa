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

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.imgArtPath,
    required this.title,
    required this.description,
    this.compact = false,
  });

  final String imgArtPath;
  final String title;
  final String description;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(builder: (context, box) {
      final artSize =
          compact ? 138.0 : (box.maxHeight * .48).clamp(112.0, 312.0);
      final content = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(imgArtPath,
              width: artSize,
              height: artSize,
              fit: BoxFit.contain,
              excludeFromSemantics: true),
          SizedBox(height: compact ? 8 : 24),
          Semantics(
              header: true,
              child: Text(title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      height: 1.5,
                      fontWeight: FontWeight.bold))),
          const SizedBox(height: 10),
          Text(description,
              textAlign: TextAlign.start,
              style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant, height: 1.75)),
          const SizedBox(height: 16),
        ],
      );
      if (compact) return content;
      return SingleChildScrollView(
          child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: content));
    });
  }
}
