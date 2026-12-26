/*
 *
 *  * Copyright (c) 2024 Mindful (https://github.com/akaMrNagar/Mindful)
 *  * Author : Pawan Nagar (https://github.com/akaMrNagar)
 *  *
 *  * This source code is licensed under the GPL-2.0 license license found in the
 *  * LICENSE file in the root directory of this source tree.
 *
 */

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindful/core/database/app_database.dart';
import 'package:mindful/core/enums/app_theme_mode.dart';
import 'package:mindful/core/enums/default_home_tab.dart';
import 'package:mindful/core/extensions/ext_date_time.dart';
import 'package:mindful/core/services/drift_db_service.dart';
import 'package:mindful/core/services/method_channel_service.dart';
import 'package:mindful/core/utils/default_models_utils.dart';
import 'package:mindful/l10n/generated/app_localizations.dart';

/// A Riverpod state notifier provider that manages [MindfulSettings].
final mindfulSettingsProvider =
    StateNotifierProvider<MindfulSettingsNotifier, MindfulSettings>(
  (ref) => MindfulSettingsNotifier(),
);

/// This class manages the state of mindful settings.
class MindfulSettingsNotifier extends StateNotifier<MindfulSettings> {
  MindfulSettingsNotifier() : super(defaultMindfulSettingsModel);

  bool _initialized = false;

  // Called by the splash gate once. A failed read is retryable and never
  // writes a default record over the user's settings.
  Future<MindfulSettings> init() async {
    if (_initialized) return state;
    final dao = DriftDbService.instance.driftDb.uniqueRecordsDao;
    final settings = await dao.loadMindfulSettings();
    await MethodChannelService.instance
        .updateLocale(languageCode: settings.localeCode);
    if (!mounted || _initialized) return settings;
    state = settings;
    addListener((value) => dao.saveMindfulSettings(value),
        fireImmediately: false);
    _initialized = true;
    return state;
  }

  /// Changes the username for dashboard.
  void changeUsername(String username) =>
      state = state.copyWith(username: username);

  /// Changes the application's theme mode.
  void changeThemeMode(AppThemeMode mode) =>
      state = state.copyWith(themeMode: mode);

  /// Changes the application's color theme.
  void changeColor(String color) => state = state.copyWith(accentColor: color);

  /// Switch AMOLED dark mode
  void switchAmoledDark() =>
      state = state.copyWith(useAmoledDark: !state.useAmoledDark);

  /// Switch dynamic color
  void switchDynamicColor() =>
      state = state.copyWith(useDynamicColors: !state.useDynamicColors);

  /// Changes app locale if it is supported.
  void changeLocale(String localeCode) async {
    if (AppLocalizations.supportedLocales.any(
      (e) => e.languageCode == localeCode,
    )) {
      /// Update state
      state = state.copyWith(localeCode: localeCode);

      /// Update native side
      await MethodChannelService.instance
          .updateLocale(languageCode: localeCode);
    }
  }

  /// Changes the default initial home tab.
  void changeHomeTab(DefaultHomeTab tab) =>
      state = state.copyWith(defaultHomeTab: tab);

  /// Changes the default usage history weeks.
  void changeUsageHistoryWeeks(int weeks) =>
      state = state.copyWith(usageHistoryWeeks: weeks);

  /// Update the emergency pass count if last used timestamp is before today midnight
  /// and returns it
  int getUpdatedEmergencyPassCount() {
    final todayMidnight = DateTime.now().dateOnly;

    /// Reset emergency passes if the last timestamp is from yesterday
    if (state.lastEmergencyUsed.isBefore(todayMidnight)) {
      state = state.copyWith(leftEmergencyPasses: 3);
    }

    return state.leftEmergencyPasses;
  }

  /// Use emergency pause pass and pause the tracking service
  void useEmergencyPausePass() => state = state.copyWith(
        lastEmergencyUsed: DateTime.now(),
        leftEmergencyPasses: state.leftEmergencyPasses - 1,
      );

  /// Mark onboarding as completed
  void markOnboardingDone() => state = state.copyWith(isOnboardingDone: true);

  /// Update app version
  void updateAppVersion() => state = state.copyWith(
        appVersion: MethodChannelService.instance.deviceInfo.mindfulVersion,
      );
}
