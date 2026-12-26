// MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
//
// This source code is licensed under the GPL-2.0 license found in the
// LICENSE file in the root directory of this source tree.

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindful/core/extensions/ext_build_context.dart';
import 'package:mindful/models/pomodoro_models.dart';
import 'package:mindful/providers/apps/apps_info_provider.dart';
import 'package:mindful/providers/focus/pomodoro_provider.dart';
import 'package:mindful/providers/system/permissions_provider.dart';
import 'package:mindful/ui/common/application_icon.dart';
import 'package:mindful/ui/screens/pomodoro/pomodoro_ring.dart';
import 'package:mindful/ui/screens/pomodoro/pomodoro_style.dart';

/// Live view of the running session.
class PomodoroActiveView extends ConsumerStatefulWidget {
  const PomodoroActiveView({
    super.key,
    required this.status,
    required this.session,
  });

  final PomodoroStatus status;
  final PomodoroSession session;

  @override
  ConsumerState<PomodoroActiveView> createState() => _PomodoroActiveViewState();
}

class _PomodoroActiveViewState extends ConsumerState<PomodoroActiveView> {
  final _phrase = TextEditingController();
  bool _wrongPhrase = false;

  PomodoroNotifier get _notifier => ref.read(pomodoroProvider.notifier);

  @override
  void dispose() {
    _phrase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final config = session.config;
    final colors = PomodoroColors.accent(session.phase);
    final segments = config.segments;
    final elapsed = session.duration - session.remaining;
    final fraction = session.duration.inMilliseconds == 0
        ? 0.0
        : session.remaining.inMilliseconds / session.duration.inMilliseconds;
    final next = session.index + 1 < segments.length
        ? segments[session.index + 1]
        : null;
    final locked = session.isBreak
        ? config.lockedApps
            .where((a) => !config.breakAllowedApps.contains(a))
            .toList()
        : config.lockedApps;
    final emergencyLeft = session.emergencyLeft;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        if (!widget.status.filterActive) _filterWarning(context),
        const SizedBox(height: 4),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: colors),
              borderRadius: BorderRadius.circular(40),
            ),
            child: Text(
              context.phaseName(session.phase),
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          context.locale.pomodoro_round_of(
            context.digits(session.focusNumber),
            context.digits(session.focusTotal),
          ),
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
        ),
        const SizedBox(height: 12),
        Center(
          child: PomodoroRing(
            progress: fraction,
            colors: colors,
            time: context.clock(session.remaining),
            caption: context.phaseName(session.phase),
          ),
        ),
        const SizedBox(height: 16),
        PomodoroTimelineBar(
          segments: segments,
          currentIndex: session.index,
          currentProgress: session.duration.inMilliseconds == 0
              ? 0
              : elapsed.inMilliseconds / session.duration.inMilliseconds,
        ),
        const SizedBox(height: 10),
        Text(
          next == null
              ? context.locale.pomodoro_next_finish
              : context.locale.pomodoro_next(
                  context.phaseName(next.phase),
                  context.humanDuration(next.duration),
                ),
          textAlign: TextAlign.center,
          style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
        ),
        const SizedBox(height: 10),
        if (emergencyLeft != null) _emergencyCard(context, emergencyLeft),
        if (session.isBreak) ...[
          GradientButton(
            label: context.locale.pomodoro_skip_break,
            icon: FluentIcons.arrow_right_20_filled,
            colors: const [PomodoroColors.mint, PomodoroColors.aqua],
            onPressed: _notifier.skipBreak,
          ),
          const SizedBox(height: 4),
          if (config.breakAllowedApps.isNotEmpty)
            _appsCard(context.locale.pomodoro_open_now,
                FluentIcons.lock_open_20_regular, config.breakAllowedApps),
        ],
        if (locked.isNotEmpty && emergencyLeft == null) ...[
          _appsCard(context.locale.pomodoro_locked_now,
              FluentIcons.lock_closed_20_regular, locked),
          const SizedBox(height: 4),
          _emergencyButton(context),
        ],
        const SizedBox(height: 8),
        _exit(context),
      ],
    );
  }

  Widget _emergencyButton(BuildContext context) {
    final left = widget.status.emergencyPasses;
    return Center(
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: PomodoroColors.sunset,
          side: BorderSide(
              color: PomodoroColors.sunset.withValues(alpha: 0.5)),
        ),
        icon: const Icon(FluentIcons.fire_20_filled, size: 18),
        label: Text(
          context.locale.pomodoro_pass_button(context.digits(left)),
          textAlign: TextAlign.center,
        ),
        onPressed: () => _useEmergency(context),
      ),
    );
  }

  Widget _emergencyCard(BuildContext context, Duration left) => GlassCard(
        tint: PomodoroColors.sunset,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CardTitle(
              FluentIcons.fire_20_filled,
              context.locale.pomodoro_pass_active,
              trailing: Text(
                context.clock(left),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800),
              ),
            ),
            GradientButton(
              label: context.locale.pomodoro_pass_end,
              icon: FluentIcons.lock_closed_20_filled,
              onPressed: _notifier.endEmergency,
            ),
          ],
        ),
      );

  Future<void> _useEmergency(BuildContext context) async {
    final left = widget.status.emergencyPasses;
    if (left <= 0) {
      context.showSnackAlert(context.locale.pomodoro_pass_none);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(FluentIcons.fire_24_filled,
            color: PomodoroColors.sunset),
        title: Text(context.locale.pomodoro_pass_title),
        content: Text(
          context.locale.pomodoro_pass_info(context.digits(left)),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.locale.dialog_button_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.locale.pomodoro_pass_use),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final result = await _notifier.useEmergency();
    if (result == 'noPass' && context.mounted) {
      context.showSnackAlert(context.locale.pomodoro_pass_none);
    }
  }

  Widget _appsCard(String title, IconData icon, List<String> apps) {
    final infos = ref.watch(appsInfoProvider).valueOrNull ?? const {};
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardTitle(icon, title),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final app in apps)
                infos[app] == null
                    ? Chip(label: Text(app.split('.').last))
                    : Tooltip(
                        message: infos[app]!.name,
                        child:
                            ApplicationIcon(appInfo: infos[app]!, size: 16),
                      ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _filterWarning(BuildContext context) => GlassCard(
        tint: PomodoroColors.tomato,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.locale.pomodoro_filter_off,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
            const SizedBox(height: 8),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: PomodoroColors.tomato,
                  foregroundColor: Colors.white),
              onPressed: () => ref
                  .read(permissionProvider.notifier)
                  .askAccessibilityPermission(),
              child: Text(context.locale.pomodoro_turn_on_accessibility),
            ),
          ],
        ),
      );

  Widget _exit(BuildContext context) {
    switch (widget.session.config.strictness) {
      case PomodoroStrictness.iron:
        return GlassCard(
          child: Row(
            children: [
              const Icon(FluentIcons.lock_shield_20_filled,
                  color: PomodoroColors.sunset),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.locale.pomodoro_iron_locked,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
            ],
          ),
        );

      case PomodoroStrictness.flexible:
        return Center(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: Colors.white70),
            icon: const Icon(FluentIcons.stop_20_regular),
            label: Text(context.locale.pomodoro_end),
            onPressed: () => _confirmEnd(context),
          ),
        );

      case PomodoroStrictness.strict:
        final coolDown = widget.session.exitCoolDown;
        if (coolDown == null) {
          return Center(
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.white60),
              icon: const Icon(FluentIcons.sign_out_20_regular, size: 18),
              label: Text(context.locale.pomodoro_emergency_exit),
              onPressed: () {
                _phrase.clear();
                _wrongPhrase = false;
                _notifier.requestExit();
              },
            ),
          );
        }
        return _strictExit(context, coolDown);
    }
  }

  Widget _strictExit(BuildContext context, Duration coolDown) {
    final waiting = coolDown > Duration.zero;
    final seconds = (coolDown.inMilliseconds + 999) ~/ 1000;
    return GlassCard(
      tint: PomodoroColors.tomato,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (waiting)
            Text(
              context.locale.pomodoro_exit_wait(context.digits(seconds)),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700),
            )
          else ...[
            Text(context.locale.pomodoro_exit_type,
                style: const TextStyle(color: Colors.white, fontSize: 13)),
            const SizedBox(height: 6),
            Text(
              '«${context.locale.pomodoro_exit_phrase}»',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: PomodoroColors.sunset, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _phrase,
              autocorrect: false,
              enableSuggestions: false,
              enableInteractiveSelection: false,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                errorText: _wrongPhrase
                    ? context.locale.pomodoro_exit_wrong
                    : null,
              ),
              onChanged: (_) {
                if (_wrongPhrase) setState(() => _wrongPhrase = false);
              },
            ),
          ],
          const SizedBox(height: 10),
          GradientButton(
            label: context.locale.pomodoro_exit_keep,
            colors: const [PomodoroColors.mint, PomodoroColors.aqua],
            onPressed: () {
              FocusManager.instance.primaryFocus?.unfocus();
              _notifier.cancelExit();
            },
          ),
          if (!waiting)
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.white70),
              onPressed: () async {
                final result = await _notifier.confirmExit(_phrase.text);
                if (mounted && result == 'phrase') {
                  setState(() => _wrongPhrase = true);
                }
              },
              child: Text(context.locale.pomodoro_exit_confirm),
            ),
        ],
      ),
    );
  }

  Future<void> _confirmEnd(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.locale.pomodoro_end),
        content: Text(context.locale.pomodoro_end_confirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.locale.pomodoro_exit_keep),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.locale.pomodoro_end),
          ),
        ],
      ),
    );
    if (confirmed == true) await _notifier.endFlexible();
  }
}
