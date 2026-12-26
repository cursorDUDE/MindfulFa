// MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
//
// This source code is licensed under the GPL-2.0 license found in the
// LICENSE file in the root directory of this source tree.

import 'package:flutter/material.dart';
import 'package:mindful/core/extensions/ext_build_context.dart';
import 'package:mindful/models/pomodoro_models.dart';

/// Palette shared by the Pomodoro screen and its entry cards.
abstract final class PomodoroColors {
  static const tomato = Color(0xFFFF6B6B);
  static const sunset = Color(0xFFFFA06B);
  static const mint = Color(0xFF4FD1C5);
  static const aqua = Color(0xFF63B3ED);
  static const violet = Color(0xFF9F7AEA);
  static const orchid = Color(0xFFD53F8C);

  static List<Color> accent(PomodoroPhase phase) => switch (phase) {
        PomodoroPhase.focus => const [tomato, sunset],
        PomodoroPhase.shortBreak => const [mint, aqua],
        PomodoroPhase.longBreak => const [violet, orchid],
      };

  static List<Color> background(PomodoroPhase? phase) => switch (phase) {
        null => const [Color(0xFF120F26), Color(0xFF221640), Color(0xFF3B1842)],
        PomodoroPhase.focus => const [
            Color(0xFF1A0E2B),
            Color(0xFF47173F),
            Color(0xFF6E2733)
          ],
        PomodoroPhase.shortBreak => const [
            Color(0xFF061E29),
            Color(0xFF0E4453),
            Color(0xFF155E5B)
          ],
        PomodoroPhase.longBreak => const [
            Color(0xFF0E1238),
            Color(0xFF26245F),
            Color(0xFF452C74)
          ],
      };
}

/// A dark theme so the screen keeps its look in light mode too.
ThemeData pomodoroTheme(BuildContext context) {
  final scheme = ColorScheme.fromSeed(
    seedColor: PomodoroColors.tomato,
    brightness: Brightness.dark,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Vazirmatn',
    scaffoldBackgroundColor: const Color(0xFF120F26),
    extensions: Theme.of(context).extensions.values,
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? PomodoroColors.tomato : null,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: const Color(0xFF221B3A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Color(0xFF1C1631),
      surfaceTintColor: Colors.transparent,
    ),
  );
}

extension PomodoroFormat on BuildContext {
  bool get isPersianUi =>
      Localizations.localeOf(this).languageCode == 'fa';

  /// Persian digits in the Persian interface.
  String digits(Object value) {
    final text = value.toString();
    if (!isPersianUi) return text;
    return text.replaceAllMapped(
      RegExp(r'[0-9]'),
      (m) => String.fromCharCode(0x06F0 + int.parse(m[0]!)),
    );
  }

  /// MM:SS or H:MM:SS, rounded up.
  String clock(Duration value) {
    final total = (value.inMilliseconds.clamp(0, 1 << 40) + 999) ~/ 1000;
    final h = total ~/ 3600, m = total ~/ 60 % 60, s = total % 60;
    String two(int n) => n.toString().padLeft(2, '0');
    return digits(h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}');
  }

  String timeOfDay(DateTime time) => digits(
        '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}',
      );

  String humanDuration(Duration value) {
    final h = value.inHours, m = value.inMinutes % 60;
    if (h == 0) return locale.pomodoro_minutes(digits(m));
    if (m == 0) return locale.pomodoro_hours(digits(h));
    return locale.pomodoro_hours_minutes(digits(h), digits(m));
  }

  String phaseName(PomodoroPhase phase) => switch (phase) {
        PomodoroPhase.focus => locale.pomodoro_focus,
        PomodoroPhase.shortBreak => locale.pomodoro_short_break,
        PomodoroPhase.longBreak => locale.pomodoro_long_break,
      };
}

/// Frosted card used all over the screen.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.tint,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? tint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: (tint ?? Colors.white).withValues(alpha: 0.14),
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            (tint ?? Colors.white).withValues(alpha: 0.11),
            (tint ?? Colors.white).withValues(alpha: 0.04),
          ],
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class CardTitle extends StatelessWidget {
  const CardTitle(this.icon, this.title, {super.key, this.trailing});

  final IconData icon;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Icon(icon, size: 20, color: PomodoroColors.sunset),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      );
}

/// Large gradient call to action.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.colors = const [PomodoroColors.tomato, PomodoroColors.orchid],
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final IconData? icon;
  final List<Color> colors;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22);
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(colors: colors),
          boxShadow: [
            BoxShadow(
              color: colors.first.withValues(alpha: 0.35),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 58),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: Colors.white),
                      const SizedBox(width: 10),
                    ],
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
