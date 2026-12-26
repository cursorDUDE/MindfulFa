/*
 *
 *  * Copyright (c) 2024 Mindful (https://github.com/akaMrNagar/Mindful)
 *  * Author : Pawan Nagar (https://github.com/akaMrNagar)
 *  *
 *  * This source code is licensed under the GPL-2.0 license license found in the
 *  * LICENSE file in the root directory of this source tree.
 *
 */

import 'dart:math';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindful/config/navigation/app_routes.dart';
import 'package:mindful/core/extensions/ext_build_context.dart';
import 'package:mindful/core/services/auth_service.dart';
import 'package:mindful/config/navigation/navigation_service.dart';
import 'package:mindful/core/services/method_channel_service.dart';
import 'package:mindful/providers/system/mindful_settings_provider.dart';
import 'package:mindful/providers/system/parental_controls_provider.dart';
import 'package:mindful/providers/system/permissions_provider.dart';
import 'package:mindful/ui/common/breathing_widget.dart';
import 'package:mindful/ui/common/rounded_container.dart';
import 'package:mindful/core/services/crash_log_service.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _haveAllEssentialPermissions = false;
  bool _isOnboardingDone = false;
  bool _isAccessProtected = false;
  bool _isAppUpdated = false;

  @override
  void initState() {
    super.initState();
    _checkOnboardingAndPerms();
  }

  bool _failed = false;
  bool _busy = false;

  Future<void> _checkOnboardingAndPerms() async {
    if (_busy) return;
    _busy = true;
    if (_failed) setState(() => _failed = false);
    try {
      // Never continue past this gate without reading the parental lock.
      await MethodChannelService.instance.init().timeout(12.seconds);
      if (!mounted) return;
      final settings = await ref.read(mindfulSettingsProvider.notifier).init().timeout(20.seconds);
      if (!mounted) return;
      final controls = await ref.read(parentalControlsProvider.notifier).init().timeout(15.seconds);
      if (!mounted) return;
      final perms = await ref.read(permissionProvider.notifier).fetchPermissionsStatus().timeout(15.seconds);
      if (!mounted) return;
      _isOnboardingDone = settings.isOnboardingDone;
      _isAppUpdated = settings.appVersion != MethodChannelService.instance.deviceInfo.mindfulVersion;
      _haveAllEssentialPermissions = perms.hasEssentialPermissions;
      setState(() => _isAccessProtected = controls.protectedAccess);
      _isAccessProtected ? _authenticate() : _goToNextScreen(true);
    } catch (error, stack) {
      debugPrint('Mindful startup: $error');
      CrashLogService.instance.recordCrashError(error.toString(), stack.toString());
      if (mounted) setState(() => _failed = true);
    } finally {
      _busy = false;
    }
  }

  void _goToNextScreen(bool shouldDelay) async {
    if (shouldDelay && !MediaQuery.disableAnimationsOf(context)) await Future.delayed(150.ms);
    if (!mounted) return;

    if (_haveAllEssentialPermissions && _isOnboardingDone) {
      NavigationService.instance.init(showChangeLogsToo: _isAppUpdated);
    } else {
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.onboardingPath,
        arguments: {"isOnboardingDone": _isOnboardingDone},
      );
    }
  }

  void _authenticate() async {
    final isAuthenticated = await AuthService.instance.authenticate();

    /// Return if not mounted
    if (!mounted) return;

    /// If removed locks
    if (isAuthenticated == null) {
      context.showSnackAlert(
        context.locale.protected_access_removed_lock_snack_alert,
        icon: FluentIcons.fingerprint_20_filled,
      );
      return;
    }

    /// If aborted the auth
    if (!isAuthenticated) {
      context.showSnackAlert(
        context.locale.protected_access_failed_lock_snack_alert,
        icon: FluentIcons.fingerprint_20_filled,
      );

      return;
    }

    _goToNextScreen(false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final size = MediaQuery.sizeOf(context);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) => SystemNavigator.pop(),
      child: Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          BreathingWidget(
            layers: 3, animateChild: false,
            dimension: min(260, size.shortestSide * .60),
            child: RoundedContainer(circularRadius: 80,
              color: cs.secondaryContainer,
              padding: const EdgeInsets.all(14),
              child: Icon(FluentIcons.target_arrow_20_regular, size: 56, color: cs.onSecondaryContainer),
            ),
          ),
          const SizedBox(height: 16),
          Text(context.locale.app_display_name, style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(context.locale.mindful_tagline, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge?.copyWith(color: cs.onSurfaceVariant)),
          const SizedBox(height: 28),
          if (_failed) ...[
            Text(context.locale.startup_failed, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: _checkOnboardingAndPerms, icon: const Icon(Icons.refresh), label: Text(context.locale.retry_startup)),
          ] else if (_isAccessProtected)
            FilledButton.icon(icon: const Icon(FluentIcons.fingerprint_20_regular),
              label: Text(context.locale.unlock_button_label), onPressed: _authenticate),
        ]),
      )))),
    );
  }
}
