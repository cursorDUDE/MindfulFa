// MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
//
// This source code is licensed under the GPL-2.0 license found in the
// LICENSE file in the root directory of this source tree.

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindful/config/navigation/app_routes.dart';
import 'package:mindful/core/extensions/ext_build_context.dart';
import 'package:mindful/models/pomodoro_models.dart';
import 'package:mindful/providers/focus/pomodoro_provider.dart';
import 'package:mindful/providers/system/permissions_provider.dart';
import 'package:mindful/ui/screens/pomodoro/pomodoro_active_view.dart';
import 'package:mindful/ui/screens/pomodoro/pomodoro_setup_view.dart';
import 'package:mindful/ui/screens/pomodoro/pomodoro_sheets.dart';
import 'package:mindful/ui/screens/pomodoro/pomodoro_style.dart';

/// Strict Pomodoro: setup, live session and results.
class PomodoroScreen extends ConsumerStatefulWidget {
  const PomodoroScreen({super.key});

  @override
  ConsumerState<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends ConsumerState<PomodoroScreen> {
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(permissionProvider.notifier).fetchPermissionsStatus();
      ref.read(pomodoroProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(pomodoroProvider);
    final session = status?.session;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Theme(
        data: pomodoroTheme(context),
        child: Builder(
          builder: (context) => Scaffold(
            body: AnimatedContainer(
              duration: const Duration(milliseconds: 700),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: PomodoroColors.background(session?.phase),
                ),
              ),
              child: Stack(
                children: [
                  _glow(
                    top: -90,
                    start: -70,
                    color: session == null
                        ? PomodoroColors.violet
                        : PomodoroColors.accent(session.phase).first,
                  ),
                  _glow(
                    bottom: -110,
                    end: -80,
                    color: session == null
                        ? PomodoroColors.tomato
                        : PomodoroColors.accent(session.phase).last,
                  ),
                  SafeArea(
                    child: Column(
                      children: [
                        _header(context, status),
                        Expanded(child: _body(context, status)),
                        if (status != null &&
                            status.enabled &&
                            session == null)
                          _startBar(context, status),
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
  }

  Widget _glow({
    double? top,
    double? bottom,
    double? start,
    double? end,
    required Color color,
  }) =>
      PositionedDirectional(
        top: top,
        bottom: bottom,
        start: start,
        end: end,
        child: IgnorePointer(
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withValues(alpha: 0.35),
                  color.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _header(BuildContext context, PomodoroStatus? status) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 12, 4),
        child: Row(
          children: [
            BackButton(
              color: Colors.white,
              onPressed: () => context.popOrPushReplace(AppRoutes.homePath),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      '🍅 ${context.locale.pomodoro_title}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900),
                    ),
                  ),
                  Text(
                    context.locale.pomodoro_subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: 12),
                  ),
                ],
              ),
            ),
            if (status != null)
              Semantics(
                label: context.locale.pomodoro_title,
                child: Switch(
                  value: status.enabled,
                  onChanged: (v) => _setEnabled(context, status, v),
                ),
              ),
          ],
        ),
      );

  Widget _body(BuildContext context, PomodoroStatus? status) {
    if (status == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final session = status.session;
    if (session != null) {
      return PomodoroActiveView(status: status, session: session);
    }
    if (!status.enabled) return _offView(context);
    return PomodoroSetupView(status: status);
  }

  Widget _offView(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(FluentIcons.timer_off_24_regular,
                  color: Colors.white54, size: 72),
              const SizedBox(height: 16),
              Text(
                context.locale.pomodoro_off_title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                context.locale.pomodoro_off_info,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
              const SizedBox(height: 24),
              GradientButton(
                label: context.locale.pomodoro_turn_on,
                icon: FluentIcons.power_20_filled,
                onPressed: () =>
                    ref.read(pomodoroProvider.notifier).setEnabled(true),
              ),
            ],
          ),
        ),
      );

  Widget _startBar(BuildContext context, PomodoroStatus status) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
        child: SizedBox(
          width: double.infinity,
          child: GradientButton(
            label: context.locale.pomodoro_start,
            subtitle: context.humanDuration(status.config.total),
            icon: FluentIcons.play_24_filled,
            onPressed: _starting ? null : () => _start(context),
          ),
        ),
      );

  Future<void> _setEnabled(
      BuildContext context, PomodoroStatus status, bool enabled) async {
    final session = status.session;
    if (!enabled && session != null) {
      if (session.config.strictness != PomodoroStrictness.flexible) {
        context.showSnackAlert(context.locale.pomodoro_cannot_disable);
        return;
      }
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(context.locale.pomodoro_end),
          content: Text(context.locale.pomodoro_end_confirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(context.locale.dialog_button_cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(context.locale.pomodoro_end),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    final done =
        await ref.read(pomodoroProvider.notifier).setEnabled(enabled);
    if (!done && context.mounted) {
      context.showSnackAlert(context.locale.pomodoro_cannot_disable);
    }
  }

  Future<void> _start(BuildContext context) async {
    final config = ref.read(pomodoroProvider)?.config;
    if (config == null) return;
    if (config.lockedApps.isEmpty) {
      context.showSnackAlert(context.locale.pomodoro_error_no_apps);
      return;
    }
    if (config.total > PomodoroConfig.maxTotal) {
      context.showSnackAlert(context.locale.pomodoro_error_too_long);
      return;
    }

    setState(() => _starting = true);
    try {
      final p = await ref
          .read(permissionProvider.notifier)
          .fetchPermissionsStatus();
      if (!context.mounted) return;
      final complete = p.haveAccessibilityPermission &&
          p.haveDisplayOverlayPermission &&
          p.haveUsageAccessPermission &&
          p.haveNotificationPermission &&
          p.haveAlarmsPermission;
      if (!complete && !await showPomodoroPermissionsSheet(context)) return;
      if (!context.mounted || !await _confirm(context, config)) return;

      final result = await ref.read(pomodoroProvider.notifier).start();
      if (!context.mounted || result == 'ok') return;
      if (result == 'permissions') {
        await showPomodoroPermissionsSheet(context);
        return;
      }
      context.showSnackAlert(switch (result) {
        'noApps' => context.locale.pomodoro_error_no_apps,
        'tooLong' => context.locale.pomodoro_error_too_long,
        _ => context.locale.pomodoro_error_generic,
      });
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<bool> _confirm(BuildContext context, PomodoroConfig config) async {
    final duration = context.humanDuration(config.total);
    final info = switch (config.strictness) {
      PomodoroStrictness.flexible =>
        context.locale.pomodoro_confirm_flexible(duration),
      PomodoroStrictness.strict =>
        context.locale.pomodoro_confirm_strict(duration),
      PomodoroStrictness.iron =>
        context.locale.pomodoro_confirm_iron(duration),
    };
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            icon: const Text('🍅', style: TextStyle(fontSize: 34)),
            title: Text(context.locale.pomodoro_confirm_title),
            content: Text(info, textAlign: TextAlign.center),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(context.locale.dialog_button_cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(context.locale.pomodoro_confirm_button),
              ),
            ],
          ),
        ) ??
        false;
  }
}
