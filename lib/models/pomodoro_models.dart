// MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
//
// This source code is licensed under the GPL-2.0 license found in the
// LICENSE file in the root directory of this source tree.

import 'package:flutter/foundation.dart';

/// Names match the Kotlin enum.
enum PomodoroPhase {
  focus('FOCUS'),
  shortBreak('SHORT_BREAK'),
  longBreak('LONG_BREAK');

  const PomodoroPhase(this.code);
  final String code;

  static PomodoroPhase from(Object? code) =>
      values.firstWhere((e) => e.code == code, orElse: () => focus);
}

enum PomodoroStrictness {
  flexible('FLEXIBLE'),
  strict('STRICT'),
  iron('IRON');

  const PomodoroStrictness(this.code);
  final String code;

  static PomodoroStrictness from(Object? code) =>
      values.firstWhere((e) => e.code == code, orElse: () => strict);
}

@immutable
class PomodoroSegment {
  const PomodoroSegment(this.phase, this.duration);
  final PomodoroPhase phase;
  final Duration duration;
}

@immutable
class PomodoroConfig {
  const PomodoroConfig({
    this.focusMinutes = 25,
    this.shortBreakMinutes = 5,
    this.longBreakMinutes = 15,
    this.roundsPerSet = 3,
    this.sets = 2,
    this.lockedApps = const [],
    this.breakAllowedApps = const [],
    this.strictness = PomodoroStrictness.strict,
    this.lockSettings = true,
    this.dnd = false,
  });

  static const maxTotal = Duration(hours: 12);

  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final int roundsPerSet;
  final int sets;
  final List<String> lockedApps;
  final List<String> breakAllowedApps;
  final PomodoroStrictness strictness;
  final bool lockSettings;
  final bool dnd;

  int get focusRounds => roundsPerSet * sets;

  /// Same plan as the Android service builds.
  List<PomodoroSegment> get segments {
    final result = <PomodoroSegment>[];
    void add(PomodoroPhase phase, int minutes) =>
        result.add(PomodoroSegment(phase, Duration(minutes: minutes)));

    for (var set = 1; set <= sets; set++) {
      for (var round = 1; round <= roundsPerSet; round++) {
        add(PomodoroPhase.focus, focusMinutes);
        final lastRound = round == roundsPerSet;
        if (!lastRound) {
          add(PomodoroPhase.shortBreak, shortBreakMinutes);
        } else if (set != sets) {
          add(PomodoroPhase.longBreak, longBreakMinutes);
        }
      }
    }
    return result;
  }

  Duration get total =>
      segments.fold(Duration.zero, (sum, segment) => sum + segment.duration);

  /// Focus and breaks of one block, before its long break.
  Duration get blockDuration => Duration(
        minutes: focusMinutes * roundsPerSet +
            shortBreakMinutes * (roundsPerSet - 1),
      );

  PomodoroConfig copyWith({
    int? focusMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? roundsPerSet,
    int? sets,
    List<String>? lockedApps,
    List<String>? breakAllowedApps,
    PomodoroStrictness? strictness,
    bool? lockSettings,
    bool? dnd,
  }) {
    final locked = lockedApps ?? this.lockedApps;
    return PomodoroConfig(
      focusMinutes: (focusMinutes ?? this.focusMinutes).clamp(1, 120),
      shortBreakMinutes:
          (shortBreakMinutes ?? this.shortBreakMinutes).clamp(1, 30),
      longBreakMinutes: (longBreakMinutes ?? this.longBreakMinutes).clamp(1, 60),
      roundsPerSet: (roundsPerSet ?? this.roundsPerSet).clamp(1, 8),
      sets: (sets ?? this.sets).clamp(1, 6),
      lockedApps: List.unmodifiable(locked),
      breakAllowedApps: List.unmodifiable(
        (breakAllowedApps ?? this.breakAllowedApps).where(locked.contains),
      ),
      strictness: strictness ?? this.strictness,
      lockSettings: lockSettings ?? this.lockSettings,
      dnd: dnd ?? this.dnd,
    );
  }

  factory PomodoroConfig.fromMap(Map<String, dynamic> map) {
    const base = PomodoroConfig();
    List<String> list(String key) =>
        (map[key] as List<dynamic>? ?? []).whereType<String>().toList();
    return PomodoroConfig(
      focusMinutes: map['focusMinutes'] as int? ?? base.focusMinutes,
      shortBreakMinutes:
          map['shortBreakMinutes'] as int? ?? base.shortBreakMinutes,
      longBreakMinutes:
          map['longBreakMinutes'] as int? ?? base.longBreakMinutes,
      roundsPerSet: map['roundsPerSet'] as int? ?? base.roundsPerSet,
      sets: map['sets'] as int? ?? base.sets,
      lockedApps: list('lockedApps'),
      breakAllowedApps: list('breakAllowedApps'),
      strictness: PomodoroStrictness.from(map['strictness']),
      lockSettings: map['lockSettings'] as bool? ?? base.lockSettings,
      dnd: map['dnd'] as bool? ?? base.dnd,
    );
  }

  Map<String, dynamic> toMap() => {
        'focusMinutes': focusMinutes,
        'shortBreakMinutes': shortBreakMinutes,
        'longBreakMinutes': longBreakMinutes,
        'roundsPerSet': roundsPerSet,
        'sets': sets,
        'lockedApps': lockedApps,
        'breakAllowedApps': breakAllowedApps,
        'strictness': strictness.code,
        'lockSettings': lockSettings,
        'dnd': dnd,
      };
}

@immutable
class PomodoroSession {
  const PomodoroSession({
    required this.config,
    required this.phase,
    required this.index,
    required this.remaining,
    required this.duration,
    required this.focusNumber,
    required this.focusTotal,
    required this.focusDone,
    this.exitCoolDown,
    this.emergencyLeft,
  });

  final PomodoroConfig config;
  final PomodoroPhase phase;
  final int index;
  final Duration remaining;
  final Duration duration;
  final int focusNumber;
  final int focusTotal;
  final int focusDone;

  /// Null until leaving a strict session was requested.
  final Duration? exitCoolDown;

  /// Time left of the running emergency pass, null when none is running.
  final Duration? emergencyLeft;

  bool get isBreak => phase != PomodoroPhase.focus;

  factory PomodoroSession.fromMap(Map<String, dynamic> map) {
    Duration ms(Object? value) => Duration(milliseconds: (value as num).toInt());
    final coolDown = map['exitCoolDownMs'];
    final emergency = map['emergencyLeftMs'];
    return PomodoroSession(
      config: PomodoroConfig.fromMap(map['config'] as Map<String, dynamic>),
      phase: PomodoroPhase.from(map['phase']),
      index: map['index'] as int,
      remaining: ms(map['remainingMs']),
      duration: ms(map['durationMs']),
      focusNumber: map['focusNumber'] as int,
      focusTotal: map['focusTotal'] as int,
      focusDone: map['focusDone'] as int,
      exitCoolDown: coolDown == null ? null : ms(coolDown),
      emergencyLeft: emergency == null ? null : ms(emergency),
    );
  }
}

@immutable
class PomodoroResult {
  const PomodoroResult(this.completed, this.focusDone, this.focusTotal);
  final bool completed;
  final int focusDone;
  final int focusTotal;
}

@immutable
class PomodoroStatus {
  const PomodoroStatus({
    this.enabled = true,
    this.config = const PomodoroConfig(),
    this.session,
    this.filterActive = false,
    this.todayRounds = 0,
    this.todayMinutes = 0,
    this.result,
    this.emergencyPasses = 3,
  });

  /// Emergency passes left today.
  final int emergencyPasses;

  final bool enabled;
  final PomodoroConfig config;
  final PomodoroSession? session;
  final bool filterActive;
  final int todayRounds;
  final int todayMinutes;
  final PomodoroResult? result;

  factory PomodoroStatus.fromMap(Map<String, dynamic> map) {
    final session = map['session'] as Map<String, dynamic>?;
    final stats = map['stats'] as Map<String, dynamic>? ?? const {};
    final result = map['result'] as Map<String, dynamic>?;
    return PomodoroStatus(
      enabled: map['enabled'] as bool? ?? true,
      config: PomodoroConfig.fromMap(
        map['config'] as Map<String, dynamic>? ?? const {},
      ),
      session: session == null ? null : PomodoroSession.fromMap(session),
      filterActive: map['filterActive'] as bool? ?? false,
      todayRounds: stats['rounds'] as int? ?? 0,
      todayMinutes: stats['minutes'] as int? ?? 0,
      emergencyPasses: map['emergencyPasses'] as int? ?? 3,
      result: result == null
          ? null
          : PomodoroResult(
              result['completed'] as bool? ?? false,
              result['focusDone'] as int? ?? 0,
              result['focusTotal'] as int? ?? 0,
            ),
    );
  }
}
