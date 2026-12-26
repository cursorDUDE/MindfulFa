// MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
//
// This source code is licensed under the GPL-2.0 license found in the
// LICENSE file in the root directory of this source tree.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindful/models/pomodoro_models.dart';

/// Talks to the Android side that owns the session.
class PomodoroChannel {
  const PomodoroChannel();

  static const _channel =
      MethodChannel('com.mindful.android.methodchannel.fg');

  Future<PomodoroStatus> status() async {
    final json = await _channel.invokeMethod<String>('pomodoroStatus');
    return PomodoroStatus.fromMap(
      jsonDecode(json ?? '{}') as Map<String, dynamic>,
    );
  }

  Future<void> saveConfig(PomodoroConfig config) => _channel.invokeMethod(
        'pomodoroSaveConfig',
        jsonEncode(config.toMap()),
      );

  Future<bool> setEnabled(bool enabled) async =>
      await _channel.invokeMethod<bool>('pomodoroSetEnabled', enabled) ?? false;

  /// Returns "ok" or an error code.
  Future<String> start(PomodoroConfig config) async =>
      await _channel.invokeMethod<String>(
        'pomodoroStart',
        jsonEncode(config.toMap()),
      ) ??
      'error';

  Future<void> skipBreak() => _channel.invokeMethod('pomodoroSkipBreak');
  Future<void> endFlexible() => _channel.invokeMethod('pomodoroEndFlexible');
  Future<void> requestExit() => _channel.invokeMethod('pomodoroRequestExit');
  Future<void> cancelExit() => _channel.invokeMethod('pomodoroCancelExit');

  Future<String> confirmExit(String phrase) async =>
      await _channel.invokeMethod<String>('pomodoroConfirmExit', phrase) ??
      'error';

  /// Returns "ok" or an error code.
  Future<String> useEmergency() async =>
      await _channel.invokeMethod<String>('pomodoroUseEmergency') ?? 'error';

  Future<void> endEmergency() => _channel.invokeMethod('pomodoroEndEmergency');

  Future<void> clearResult() => _channel.invokeMethod('pomodoroClearResult');
}

final pomodoroChannelProvider =
    Provider<PomodoroChannel>((ref) => const PomodoroChannel());

/// Null until the first status arrives.
final pomodoroProvider =
    StateNotifierProvider<PomodoroNotifier, PomodoroStatus?>(
  (ref) => PomodoroNotifier(ref.watch(pomodoroChannelProvider)),
);

class PomodoroNotifier extends StateNotifier<PomodoroStatus?>
    with WidgetsBindingObserver {
  PomodoroNotifier(this._channel) : super(null) {
    WidgetsBinding.instance.addObserver(this);
    refresh();
  }

  final PomodoroChannel _channel;
  Timer? _ticker;
  bool _foreground = true;
  Future<void>? _inFlight;
  bool _stale = false;
  int _edits = 0;

  /// A refresh asked for during another one runs again afterwards, so the
  /// result of an action is never replaced by an older status.
  Future<void> refresh() {
    if (_inFlight != null) {
      _stale = true;
      return _inFlight!;
    }
    return _inFlight = _load();
  }

  Future<void> _load() async {
    try {
      do {
        _stale = false;
        final edits = _edits;
        final status = await _channel.status();
        if (!mounted) break;
        // Settings edited while this was loading are newer than it
        if (edits == _edits) {
          state = status;
        } else {
          _stale = true;
        }
      } while (_stale);
    } on Exception catch (e) {
      debugPrint('Pomodoro status failed: $e');
    } finally {
      _inFlight = null;
      _schedule();
    }
  }

  /// Poll every second only while a session runs and the app is visible.
  void _schedule() {
    final needed = mounted && _foreground && state?.session != null;
    if (needed) {
      _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => refresh());
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState appState) {
    _foreground = appState == AppLifecycleState.resumed;
    if (_foreground) refresh();
    _schedule();
  }

  /// Applies an edit immediately and persists it.
  Future<void> updateConfig(PomodoroConfig config) async {
    final current = state ?? const PomodoroStatus();
    state = PomodoroStatus(
      enabled: current.enabled,
      config: config,
      session: current.session,
      filterActive: current.filterActive,
      todayRounds: current.todayRounds,
      todayMinutes: current.todayMinutes,
      result: current.result,
      emergencyPasses: current.emergencyPasses,
    );
    _edits++;
    await _channel.saveConfig(config);
  }

  Future<bool> setEnabled(bool enabled) async {
    final done = await _channel.setEnabled(enabled);
    await refresh();
    return done;
  }

  Future<String> start() async {
    final result =
        await _channel.start(state?.config ?? const PomodoroConfig());
    await refresh();
    return result;
  }

  Future<void> skipBreak() => _channel.skipBreak().then((_) => refresh());
  Future<void> endFlexible() => _channel.endFlexible().then((_) => refresh());
  Future<void> requestExit() => _channel.requestExit().then((_) => refresh());
  Future<void> cancelExit() => _channel.cancelExit().then((_) => refresh());

  Future<String> confirmExit(String phrase) async {
    final result = await _channel.confirmExit(phrase);
    await refresh();
    return result;
  }

  Future<String> useEmergency() async {
    final result = await _channel.useEmergency();
    await refresh();
    return result;
  }

  Future<void> endEmergency() =>
      _channel.endEmergency().then((_) => refresh());

  Future<void> dismissResult() =>
      _channel.clearResult().then((_) => refresh());

  @override
  void dispose() {
    _ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
