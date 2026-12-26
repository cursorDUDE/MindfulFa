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
import 'package:skeletonizer/skeletonizer.dart';

class AppTheme {
  static const _kSeedColor = Colors.indigo;
  static const kFontFamily = 'Vazirmatn';

  static final _kShimmerEffect = ShimmerEffect(
    highlightColor: Colors.white.withValues(alpha: 0.6),
    baseColor: Colors.grey.withValues(alpha: 0.3),
  );

  /// Smooth iOS-inspired Liquid Glass superellipse page transitions
  static const _kPageTransitionTheme = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: GlassPageTransitionsBuilder(
        transitionCornerRadius: 36.0,
      ),
      TargetPlatform.iOS: GlassPageTransitionsBuilder(),
    },
  );

  static const persianColorNames = {
    'Amber': 'کهربایی',
    'Blue': 'آبی',
    'Blue Grey': 'آبی خاکستری',
    'Brown': 'قهوه\u200cای',
    'Cyan': 'فیروزه\u200cای',
    'Deep Orange': 'نارنجی تیره',
    'Deep Purple': 'بنفش تیره',
    'Green': 'سبز',
    'Grey': 'خاکستری',
    'Indigo': 'نیلی',
    'Light Blue': 'آبی روشن',
    'Light Green': 'سبز روشن',
    'Lime': 'لیمویی',
    'Orange': 'نارنجی',
    'Pink': 'صورتی',
    'Purple': 'بنفش',
    'Red': 'قرمز',
    'Teal': 'سبزآبی',
    'Yellow': 'زرد',
  };

  static final materialColors = <String, MaterialColor>{
    'Amber': Colors.amber,
    'Blue': Colors.blue,
    'Blue Grey': Colors.blueGrey,
    'Brown': Colors.brown,
    'Cyan': Colors.cyan,
    'Deep Orange': Colors.deepOrange,
    'Deep Purple': Colors.deepPurple,
    'Green': Colors.green,
    'Grey': Colors.grey,
    'Indigo': Colors.indigo,
    'Light Blue': Colors.lightBlue,
    'Light Green': Colors.lightGreen,
    'Lime': Colors.lime,
    'Orange': Colors.orange,
    'Pink': Colors.pink,
    'Purple': Colors.purple,
    'Red': Colors.red,
    'Teal': Colors.teal,
    'Yellow': Colors.yellow,
  };

  static ThemeData _applyLiquidGlassStyling(
    ThemeData base, {
    required bool isDark,
    bool isAmoled = false,
  }) {
    final cs = base.colorScheme;
    final glassBorderColor = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.white.withValues(alpha: 0.72);
    final dialogSurface = isDark
        ? (isAmoled
            ? const Color(0xE6141418)
            : cs.surfaceContainerHigh.withValues(alpha: 0.90))
        : cs.surfaceContainerLowest.withValues(alpha: 0.92);

    return base.copyWith(
      textTheme: base.textTheme.apply(fontFamily: kFontFamily),
      primaryTextTheme: base.primaryTextTheme.apply(fontFamily: kFontFamily),
      pageTransitionsTheme: _kPageTransitionTheme,
      scaffoldBackgroundColor: isAmoled ? Colors.black : cs.surface,
      splashFactory: InkSparkle.splashFactory,
      dialogTheme: DialogThemeData(
        backgroundColor: dialogSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: glassBorderColor, width: 1.0),
        ),
        titleTextStyle: TextStyle(
          fontFamily: kFontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: cs.onSurface,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: dialogSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        dragHandleColor: cs.onSurfaceVariant.withValues(alpha: 0.35),
        dragHandleSize: const Size(40, 4.5),
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          side: BorderSide(color: glassBorderColor, width: 0.9),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          textStyle: const TextStyle(
            fontFamily: kFontFamily,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          textStyle: const TextStyle(
            fontFamily: kFontFamily,
            fontWeight: FontWeight.w500,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: const TextStyle(
            fontFamily: kFontFamily,
            fontWeight: FontWeight.w500,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: isDark
            ? cs.surfaceContainerHighest.withValues(alpha: 0.92)
            : cs.inverseSurface.withValues(alpha: 0.92),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: glassBorderColor, width: 0.8),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor:
            cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.45 : 0.6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: glassBorderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide:
              BorderSide(color: cs.outlineVariant.withValues(alpha: 0.45)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: cs.primary, width: 1.5),
        ),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 6,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 11),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
        activeTrackColor: cs.primary,
        inactiveTrackColor: cs.surfaceContainerHighest,
      ),
      extensions: [
        isDark
            ? SkeletonizerConfigData.dark(effect: _kShimmerEffect)
            : SkeletonizerConfigData(effect: _kShimmerEffect),
      ],
    );
  }

  static ThemeData darkTheme({Color? seedColor, required bool isAmoled}) {
    final base = ThemeData.from(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor ?? _kSeedColor,
        brightness: Brightness.dark,
        surface: isAmoled ? Colors.black : null,
      ),
    );
    return _applyLiquidGlassStyling(base, isDark: true, isAmoled: isAmoled);
  }

  static ThemeData lightTheme({Color? seedColor}) {
    final base = ThemeData.from(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor ?? _kSeedColor,
        brightness: Brightness.light,
      ),
    );
    return _applyLiquidGlassStyling(base, isDark: false);
  }
}
