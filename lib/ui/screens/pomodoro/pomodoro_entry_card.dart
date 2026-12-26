// MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
//
// This source code is licensed under the GPL-2.0 license found in the
// LICENSE file in the root directory of this source tree.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindful/config/navigation/app_routes.dart';
import 'package:mindful/core/extensions/ext_build_context.dart';
import 'package:mindful/models/pomodoro_models.dart';
import 'package:mindful/providers/focus/pomodoro_provider.dart';
import 'package:mindful/ui/screens/pomodoro/pomodoro_style.dart';

/// Gradient shortcut to the Pomodoro screen, hidden while the feature is off.
class PomodoroEntryCard extends ConsumerWidget {
  const PomodoroEntryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(pomodoroProvider);
    final session = status?.session;
    if (status == null || (!status.enabled && session == null)) {
      return const SizedBox.shrink();
    }

    final colors = session == null
        ? const [Color(0xFF6E2733), Color(0xFF3B1842)]
        : PomodoroColors.background(session.phase).sublist(1);
    final accent =
        PomodoroColors.accent(session?.phase ?? PomodoroPhase.focus);
    final radius = BorderRadius.circular(24);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: AlignmentDirectional.centerStart,
            end: AlignmentDirectional.centerEnd,
            colors: colors,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.pomodoroPath),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: accent),
                    ),
                    child: const Text('🍅', style: TextStyle(fontSize: 26)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.locale.pomodoro_title,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800),
                        ),
                        Text(
                          session == null
                              ? context.locale.pomodoro_dashboard_idle
                              : context.locale.pomodoro_live(
                                  context.phaseName(session.phase),
                                  context.clock(session.remaining),
                                ),
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.82),
                              fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      color: Colors.white70, size: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
