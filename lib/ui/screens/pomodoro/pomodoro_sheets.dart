// MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
//
// This source code is licensed under the GPL-2.0 license found in the
// LICENSE file in the root directory of this source tree.

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindful/core/extensions/ext_build_context.dart';
import 'package:mindful/models/permissions_model.dart';
import 'package:mindful/providers/apps/apps_info_provider.dart';
import 'package:mindful/providers/focus/pomodoro_provider.dart';
import 'package:mindful/providers/system/permissions_provider.dart';
import 'package:mindful/ui/common/application_icon.dart';
import 'package:mindful/ui/common/default_list_tile.dart';
import 'package:mindful/ui/common/sliver_distracting_apps_list.dart';
import 'package:mindful/ui/dialogs/modal_bottom_sheet.dart';
import 'package:mindful/ui/permissions/permission_sheet.dart';
import 'package:mindful/ui/screens/pomodoro/pomodoro_style.dart';

List<String> _toggle(List<String> list, String app, bool selected) => [
      ...list.where((e) => e != app),
      if (selected) app,
    ];

Future<void> showLockedAppsSheet(BuildContext context) =>
    showDefaultBottomSheet(
      context: context,
      headerTitle: context.locale.pomodoro_locked_apps,
      initialSize: 0.85,
      sliverBody: Consumer(
        builder: (context, ref, _) {
          final locked = ref.watch(pomodoroProvider
              .select((v) => v?.config.lockedApps ?? const <String>[]));
          return SliverDistractingAppsList(
            distractingApps: locked,
            onSelectionChanged: (app, selected) {
              final config = ref.read(pomodoroProvider)!.config;
              ref.read(pomodoroProvider.notifier).updateConfig(
                    config.copyWith(
                      lockedApps: _toggle(config.lockedApps, app, selected),
                    ),
                  );
            },
          );
        },
      ),
    );

/// Apps from the locked list that open again while a break runs.
Future<void> showBreakAppsSheet(BuildContext context) =>
    showDefaultBottomSheet(
      context: context,
      headerTitle: context.locale.pomodoro_break_apps,
      initialSize: 0.7,
      sliverBody: Consumer(
        builder: (context, ref, _) {
          final config =
              ref.watch(pomodoroProvider.select((v) => v?.config))!;
          final infos = ref.watch(appsInfoProvider).valueOrNull ?? const {};
          return SliverList.builder(
            itemCount: config.lockedApps.length,
            itemBuilder: (context, i) {
              final app = config.lockedApps[i];
              final info = infos[app];
              final allowed = config.breakAllowedApps.contains(app);
              return DefaultListTile(
                leading: info == null
                    ? const Icon(FluentIcons.apps_20_regular)
                    : ApplicationIcon(appInfo: info),
                titleText: info?.name ?? app,
                switchValue: allowed,
                onPressed: () =>
                    ref.read(pomodoroProvider.notifier).updateConfig(
                          config.copyWith(
                            breakAllowedApps: _toggle(
                                config.breakAllowedApps, app, !allowed),
                          ),
                        ),
              );
            },
          );
        },
      ),
    );

/// Checklist of the permissions a session relies on.
/// Completes with true when the user wants to continue.
Future<bool> showPomodoroPermissionsSheet(BuildContext context) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => const _PermissionsChecklist(),
    ) ??
    false;

class _PermissionsChecklist extends ConsumerStatefulWidget {
  const _PermissionsChecklist();

  @override
  ConsumerState<_PermissionsChecklist> createState() =>
      _PermissionsChecklistState();
}

class _PermissionsChecklistState extends ConsumerState<_PermissionsChecklist>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(permissionProvider.notifier).fetchPermissionsStatus();
    }
  }

  /// Special accesses are explained before Android settings open.
  void _explain(IconData icon, String title, String description,
      String switchLabel, VoidCallback grant,
      {bool accessibility = false}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => PermissionSheet(
        icon: icon,
        title: title,
        description: description,
        isAccessibilityPerm: accessibility,
        deviceSwitchTileLabel: switchLabel,
        onTapGrantPermission: () {
          Navigator.of(sheetContext).maybePop();
          grant();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final PermissionsModel p = ref.watch(permissionProvider);
    final notifier = ref.read(permissionProvider.notifier);
    final dnd = ref.watch(
        pomodoroProvider.select((v) => v?.config.dnd ?? false));
    final ready = p.haveAccessibilityPermission &&
        p.haveDisplayOverlayPermission &&
        p.haveUsageAccessPermission;

    Widget row(String title, bool granted, bool required, VoidCallback ask) =>
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            granted
                ? FluentIcons.checkmark_circle_24_filled
                : FluentIcons.circle_24_regular,
            color: granted
                ? PomodoroColors.mint
                : required
                    ? PomodoroColors.tomato
                    : PomodoroColors.sunset,
          ),
          title: Text(title, style: const TextStyle(fontSize: 14)),
          subtitle: Text(
            required
                ? context.locale.pomodoro_required
                : context.locale.pomodoro_recommended,
            style: const TextStyle(fontSize: 12),
          ),
          trailing: granted
              ? null
              : FilledButton.tonal(
                  onPressed: ask,
                  child: Text(context.locale.pomodoro_grant),
                ),
        );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.locale.pomodoro_permissions_title,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800)),
            Text(context.locale.pomodoro_permissions_info,
                style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 8),
            row(
              context.locale.pomodoro_perm_accessibility,
              p.haveAccessibilityPermission,
              true,
              () => _explain(
                FluentIcons.accessibility_20_filled,
                context.locale.permission_accessibility_title,
                context.locale.permission_accessibility_info,
                context.locale.permission_accessibility_device_tile_label,
                notifier.askAccessibilityPermission,
                accessibility: true,
              ),
            ),
            row(
              context.locale.pomodoro_perm_overlay,
              p.haveDisplayOverlayPermission,
              true,
              () => _explain(
                FluentIcons.app_recent_20_filled,
                context.locale.permission_overlay_title,
                context.locale.permission_overlay_info,
                context.locale.permission_overlay_device_tile_label,
                notifier.askDisplayOverlayPermission,
              ),
            ),
            row(
              context.locale.pomodoro_perm_usage,
              p.haveUsageAccessPermission,
              true,
              () => _explain(
                FluentIcons.data_pie_20_filled,
                context.locale.permission_usage_title,
                context.locale.permission_usage_info,
                context.locale.permission_usage_device_tile_label,
                notifier.askUsageAccessPermission,
              ),
            ),
            row(context.locale.pomodoro_perm_notifications,
                p.haveNotificationPermission, false,
                notifier.askNotificationPermission),
            row(context.locale.pomodoro_perm_alarms, p.haveAlarmsPermission,
                false, notifier.askExactAlarmPermission),
            row(
                context.locale.pomodoro_perm_battery,
                p.haveIgnoreOptimizationPermission,
                false,
                notifier.askIgnoreBatteryOptimizationPermission),
            if (dnd)
              row(context.locale.pomodoro_perm_dnd, p.haveDndPermission, false,
                  notifier.askDndPermission),
            const SizedBox(height: 12),
            GradientButton(
              label: context.locale.pomodoro_start,
              icon: FluentIcons.play_20_filled,
              onPressed: ready ? () => Navigator.of(context).pop(true) : null,
            ),
          ],
        ),
      ),
    );
  }
}
