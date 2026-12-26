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
import 'package:mindful/providers/focus/focus_mode_provider.dart';
import 'package:mindful/providers/focus/pomodoro_provider.dart';
import 'package:mindful/providers/system/permissions_provider.dart';
import 'package:mindful/ui/common/application_icon.dart';
import 'package:mindful/ui/screens/pomodoro/pomodoro_ring.dart';
import 'package:mindful/ui/screens/pomodoro/pomodoro_sheets.dart';
import 'package:mindful/ui/screens/pomodoro/pomodoro_style.dart';

enum _Preset {
  classic(25, 5, 15, 3, 2),
  deep(50, 10, 20, 2, 2),
  light(15, 3, 10, 4, 1);

  const _Preset(
      this.focus, this.shortBreak, this.longBreak, this.rounds, this.sets);
  final int focus, shortBreak, longBreak, rounds, sets;

  bool matches(PomodoroConfig c) =>
      c.focusMinutes == focus &&
      c.shortBreakMinutes == shortBreak &&
      c.longBreakMinutes == longBreak &&
      c.roundsPerSet == rounds &&
      c.sets == sets;

  PomodoroConfig apply(PomodoroConfig c) => c.copyWith(
        focusMinutes: focus,
        shortBreakMinutes: shortBreak,
        longBreakMinutes: longBreak,
        roundsPerSet: rounds,
        sets: sets,
      );
}

/// Everything shown while no session is running.
class PomodoroSetupView extends ConsumerWidget {
  const PomodoroSetupView({super.key, required this.status});

  final PomodoroStatus status;

  void _update(WidgetRef ref, PomodoroConfig config) =>
      ref.read(pomodoroProvider.notifier).updateConfig(config);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = status.config;
    final rounds = context.digits(config.roundsPerSet);
    final block = context.humanDuration(config.blockDuration);
    final summary = config.sets > 1
        ? context.locale.pomodoro_block_summary(rounds, block,
            context.humanDuration(Duration(minutes: config.longBreakMinutes)))
        : context.locale.pomodoro_single_block_summary(
            rounds, context.humanDuration(config.total));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        if (status.result != null) _ResultBanner(status.result!),
        const SizedBox(height: 8),
        Center(
          child: PomodoroRing(
            size: 230,
            progress: 1,
            colors: PomodoroColors.accent(PomodoroPhase.focus),
            time: context.clock(Duration(minutes: config.focusMinutes)),
            caption: context.locale.pomodoro_focus,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          summary,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.82),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 14),
        _presets(context, ref, config),
        const SizedBox(height: 6),
        _plan(context, ref, config),
        _preview(context, config),
        _apps(context, ref, config),
        _strictness(context, ref, config),
        if (status.todayRounds > 0) _today(context),
      ],
    );
  }

  Widget _presets(BuildContext context, WidgetRef ref, PomodoroConfig config) {
    final selected = _Preset.values.where((p) => p.matches(config)).firstOrNull;
    String name(_Preset? preset) => switch (preset) {
          _Preset.classic => context.locale.pomodoro_preset_classic,
          _Preset.deep => context.locale.pomodoro_preset_deep,
          _Preset.light => context.locale.pomodoro_preset_light,
          null => context.locale.pomodoro_preset_custom,
        };

    Widget chip(_Preset? preset) {
      final active = preset == selected;
      return ChoiceChip(
        label: Text(
          preset == null
              ? name(preset)
              : '${name(preset)}  ${context.digits('${preset.focus}/${preset.shortBreak}')}',
        ),
        selected: active,
        showCheckmark: false,
        selectedColor: PomodoroColors.tomato,
        backgroundColor: Colors.white.withValues(alpha: 0.07),
        labelStyle: TextStyle(
          color: Colors.white,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
        ),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
        onSelected:
            preset == null ? null : (_) => _update(ref, preset.apply(config)),
      );
    }

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final preset in _Preset.values) chip(preset),
        if (selected == null) chip(null),
      ],
    );
  }

  Widget _plan(BuildContext context, WidgetRef ref, PomodoroConfig config) {
    String minutes(int v) => context.locale.pomodoro_minutes(context.digits(v));
    // Fine steps for short values, five minute steps above that
    int up(int v) => v < 5 ? v + 1 : (v ~/ 5 + 1) * 5;
    int down(int v) => v <= 5 ? v - 1 : ((v - 1) ~/ 5) * 5;

    return GlassCard(
      child: Column(
        children: [
          CardTitle(
              FluentIcons.timer_20_regular, context.locale.pomodoro_plan),
          _Stepper(
            label: context.locale.pomodoro_focus,
            value: minutes(config.focusMinutes),
            color: PomodoroColors.tomato,
            onMinus: config.focusMinutes > 1
                ? () => _update(ref,
                    config.copyWith(focusMinutes: down(config.focusMinutes)))
                : null,
            onPlus: config.focusMinutes < 120
                ? () => _update(
                    ref, config.copyWith(focusMinutes: up(config.focusMinutes)))
                : null,
          ),
          _Stepper(
            label: context.locale.pomodoro_short_break,
            value: minutes(config.shortBreakMinutes),
            color: PomodoroColors.mint,
            onMinus: config.shortBreakMinutes > 1
                ? () => _update(
                    ref,
                    config.copyWith(
                        shortBreakMinutes: config.shortBreakMinutes - 1))
                : null,
            onPlus: config.shortBreakMinutes < 30
                ? () => _update(
                    ref,
                    config.copyWith(
                        shortBreakMinutes: config.shortBreakMinutes + 1))
                : null,
          ),
          _Stepper(
            label: context.locale.pomodoro_long_break,
            value: minutes(config.longBreakMinutes),
            color: PomodoroColors.violet,
            onMinus: config.longBreakMinutes > 1
                ? () => _update(
                    ref,
                    config.copyWith(
                        longBreakMinutes: down(config.longBreakMinutes)))
                : null,
            onPlus: config.longBreakMinutes < 60
                ? () => _update(
                    ref,
                    config.copyWith(
                        longBreakMinutes: up(config.longBreakMinutes)))
                : null,
          ),
          _Stepper(
            label: context.locale.pomodoro_rounds,
            value: context.digits(config.roundsPerSet),
            onMinus: config.roundsPerSet > 1
                ? () => _update(ref,
                    config.copyWith(roundsPerSet: config.roundsPerSet - 1))
                : null,
            onPlus: config.roundsPerSet < 8
                ? () => _update(ref,
                    config.copyWith(roundsPerSet: config.roundsPerSet + 1))
                : null,
          ),
          _Stepper(
            label: context.locale.pomodoro_sets,
            value: context.digits(config.sets),
            onMinus: config.sets > 1
                ? () => _update(ref, config.copyWith(sets: config.sets - 1))
                : null,
            onPlus: config.sets < 6
                ? () => _update(ref, config.copyWith(sets: config.sets + 1))
                : null,
          ),
        ],
      ),
    );
  }

  Widget _preview(BuildContext context, PomodoroConfig config) {
    final total = config.total;
    final segments = config.segments;
    final phases = {for (final s in segments) s.phase};
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PomodoroTimelineBar(segments: segments),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            children: [
              for (final phase in phases)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                        radius: 5,
                        backgroundColor: PomodoroColors.accent(phase).first),
                    const SizedBox(width: 6),
                    Text(
                      context.phaseName(phase),
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 12),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            context.locale.pomodoro_total(
              context.humanDuration(total),
              context.timeOfDay(DateTime.now().add(total)),
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600),
          ),
          if (total > PomodoroConfig.maxTotal)
            Text(
              context.locale.pomodoro_error_too_long,
              textAlign: TextAlign.center,
              style: const TextStyle(color: PomodoroColors.tomato),
            ),
        ],
      ),
    );
  }

  Widget _apps(BuildContext context, WidgetRef ref, PomodoroConfig config) {
    final focusApps = ref.watch(
        focusModeProvider.select((v) => v.focusProfile.distractingApps));
    final missing =
        focusApps.where((a) => !config.lockedApps.contains(a)).toList();

    return GlassCard(
      child: Column(
        children: [
          CardTitle(FluentIcons.lock_closed_20_regular,
              context.locale.pomodoro_app_lock),
          _AppsRow(
            title: context.locale.pomodoro_locked_apps,
            apps: config.lockedApps,
            emptyText: context.locale.pomodoro_locked_apps_empty,
            onTap: () => showLockedAppsSheet(context),
          ),
          _AppsRow(
            title: context.locale.pomodoro_break_apps,
            apps: config.breakAllowedApps,
            emptyText: context.locale.pomodoro_break_apps_empty,
            info: context.locale.pomodoro_break_apps_info,
            onTap: () => config.lockedApps.isEmpty
                ? context.showSnackAlert(
                    context.locale.pomodoro_pick_locked_first)
                : showBreakAppsSheet(context),
          ),
          if (focusApps.isEmpty || missing.isNotEmpty)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
              style: TextButton.styleFrom(
                  foregroundColor: PomodoroColors.sunset),
              icon: const Icon(FluentIcons.add_circle_20_regular, size: 18),
              label: Text(context.locale.pomodoro_import_focus),
              onPressed: () {
                if (focusApps.isEmpty) {
                  context.showSnackAlert(context.locale.pomodoro_import_none);
                } else {
                  _update(
                    ref,
                    config.copyWith(
                        lockedApps: [...config.lockedApps, ...missing]),
                  );
                }
              },
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(FluentIcons.video_prohibited_20_regular,
                  size: 18, color: PomodoroColors.mint),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.locale.pomodoro_shorts_note,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.72),
                      fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _strictness(
      BuildContext context, WidgetRef ref, PomodoroConfig config) {
    Widget option(PomodoroStrictness value, IconData icon, String title,
        String info) {
      final selected = config.strictness == value;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Semantics(
          selected: selected,
          button: true,
          child: Material(
            color: selected
                ? PomodoroColors.tomato.withValues(alpha: 0.22)
                : Colors.white.withValues(alpha: 0.04),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: selected
                    ? PomodoroColors.tomato
                    : Colors.white.withValues(alpha: 0.10),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _update(ref, config.copyWith(strictness: value)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(icon,
                        color: selected ? PomodoroColors.sunset : Colors.white70),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700)),
                          Text(info,
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.65),
                                  fontSize: 12)),
                        ],
                      ),
                    ),
                    if (selected)
                      const Icon(FluentIcons.checkmark_circle_20_filled,
                          color: PomodoroColors.tomato),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget toggle(String title, String info, bool value,
            ValueChanged<bool> onChanged) =>
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(title,
              style: const TextStyle(color: Colors.white, fontSize: 14)),
          subtitle: Text(info,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6), fontSize: 12)),
          value: value,
          onChanged: onChanged,
        );

    return GlassCard(
      child: Column(
        children: [
          CardTitle(FluentIcons.shield_lock_20_regular,
              context.locale.pomodoro_strictness),
          option(
              PomodoroStrictness.flexible,
              FluentIcons.emoji_20_regular,
              context.locale.pomodoro_flexible,
              context.locale.pomodoro_flexible_info),
          option(
              PomodoroStrictness.strict,
              FluentIcons.shield_20_regular,
              context.locale.pomodoro_strict,
              context.locale.pomodoro_strict_info),
          option(
              PomodoroStrictness.iron,
              FluentIcons.lock_shield_20_regular,
              context.locale.pomodoro_iron,
              context.locale.pomodoro_iron_info),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Text(
              context.locale.pomodoro_pass_note,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65), fontSize: 12),
            ),
          ),
          toggle(
            context.locale.pomodoro_lock_settings,
            context.locale.pomodoro_lock_settings_info,
            config.lockSettings,
            (v) => _update(ref, config.copyWith(lockSettings: v)),
          ),
          toggle(
            context.locale.pomodoro_dnd,
            context.locale.pomodoro_dnd_info,
            config.dnd,
            (v) {
              _update(ref, config.copyWith(dnd: v));
              if (v && !ref.read(permissionProvider).haveDndPermission) {
                ref.read(permissionProvider.notifier).askDndPermission();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _today(BuildContext context) => GlassCard(
        child: Row(
          children: [
            const Text('🔥', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.locale.pomodoro_today,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700)),
                  Text(
                    context.locale.pomodoro_today_stats(
                      context.digits(status.todayRounds),
                      context.humanDuration(
                          Duration(minutes: status.todayMinutes)),
                    ),
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    Widget button(IconData icon, VoidCallback? onPressed, String tooltip) =>
        IconButton(
          tooltip: '$tooltip $label',
          visualDensity: VisualDensity.compact,
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.08),
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white24,
          ),
          onPressed: onPressed,
          icon: Icon(icon, size: 18),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          if (color != null) ...[
            CircleAvatar(radius: 5, backgroundColor: color),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(label,
                style: const TextStyle(color: Colors.white, fontSize: 14)),
          ),
          button(FluentIcons.subtract_20_regular, onMinus, '−'),
          SizedBox(
            width: 82,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
          button(FluentIcons.add_20_regular, onPlus, '+'),
        ],
      ),
    );
  }
}

class _AppsRow extends ConsumerWidget {
  const _AppsRow({
    required this.title,
    required this.apps,
    required this.emptyText,
    required this.onTap,
    this.info,
  });

  final String title;
  final List<String> apps;
  final String emptyText;
  final String? info;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final infos = ref.watch(appsInfoProvider).valueOrNull ?? const {};
    final known = apps.map((a) => infos[a]).nonNulls.toList();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700)),
                      Text(
                        apps.isEmpty
                            ? emptyText
                            : context.locale.pomodoro_apps_count(
                                context.digits(apps.length)),
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.65),
                            fontSize: 12),
                      ),
                      if (info != null)
                        Text(
                          info!,
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.45),
                              fontSize: 11),
                        ),
                      if (known.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            for (final app in known.take(7))
                              ApplicationIcon(appInfo: app, size: 13),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(FluentIcons.edit_20_regular,
                    color: Colors.white70, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultBanner extends ConsumerWidget {
  const _ResultBanner(this.result);

  final PomodoroResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GlassCard(
      tint: result.completed ? PomodoroColors.mint : PomodoroColors.sunset,
      child: Row(
        children: [
          Text(result.completed ? '🎉' : '🌱',
              style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.completed
                      ? context.locale.pomodoro_done_title
                      : context.locale.pomodoro_stopped_title,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w800),
                ),
                Text(
                  result.completed
                      ? context.locale
                          .pomodoro_done_info(context.digits(result.focusDone))
                      : context.locale.pomodoro_stopped_info(
                          context.digits(result.focusDone),
                          context.digits(result.focusTotal)),
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 13),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: const Icon(FluentIcons.dismiss_20_regular,
                color: Colors.white70),
            onPressed: () =>
                ref.read(pomodoroProvider.notifier).dismissResult(),
          ),
        ],
      ),
    );
  }
}
