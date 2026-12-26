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

class FlipCountdownText extends StatelessWidget {
  const FlipCountdownText({
    super.key,
    required this.duration,
    this.alwaysShowMinutes = true,
  });

  final Duration duration;
  final bool alwaysShowMinutes;

  /// One LTR run, so all digits change in the same frame even in an RTL page.
  static String format(Duration duration,
      {required bool persian, bool alwaysShowMinutes = true}) {
    final seconds = duration.isNegative ? 0 : duration.inSeconds;
    String two(int n) => n.toString().padLeft(2, '0');
    final value = [
      if (seconds >= 3600) two(seconds ~/ 3600),
      if (alwaysShowMinutes || seconds >= 60) two(seconds ~/ 60 % 60),
      two(seconds % 60),
    ].join(':');
    if (!persian) return value;
    return String.fromCharCodes(
        value.codeUnits.map((c) => c >= 48 && c <= 57 ? c + 0x06f0 - 48 : c));
  }

  @override
  Widget build(BuildContext context) {
    final value = format(duration,
        persian: Localizations.localeOf(context).languageCode == 'fa',
        alwaysShowMinutes: alwaysShowMinutes);
    return Center(
        child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              softWrap: false,
              textDirection: TextDirection.ltr,
              style: const TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 48,
                  fontWeight: FontWeight.w600,
                  fontFeatures: [FontFeature.tabularFigures()]),
            )));
  }
}
