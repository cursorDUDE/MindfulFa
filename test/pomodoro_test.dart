// MindfulFa strict Pomodoro tests. Added to the Persian edition by Parsa (@Im_troller).

import 'dart:convert';
import 'dart:ffi' show DynamicLibrary;
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindful/config/app_themes.dart';
import 'package:mindful/core/database/app_database.dart';
import 'package:mindful/core/services/drift_db_service.dart';
import 'package:mindful/l10n/generated/app_localizations.dart';
import 'package:mindful/models/pomodoro_models.dart';
import 'package:mindful/ui/screens/pomodoro/pomodoro_entry_card.dart';
import 'package:mindful/ui/screens/pomodoro/pomodoro_screen.dart';
import 'package:sqlite3/open.dart';

const channel = MethodChannel('com.mindful.android.methodchannel.fg');
const preview = String.fromEnvironment('PREVIEW_DIR');
const boundary = ValueKey('screen');
final messenger =
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

/// 1x1 PNG used as every app icon.
const icon =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

const apps = {
  'com.instagram.android': 'Instagram',
  'org.telegram.messenger': 'Telegram',
  'com.google.android.youtube': 'YouTube',
};

/// In-memory stand-in for the Android side.
class FakeAndroid {
  final calls = <MethodCall>[];
  bool granted = true;
  Map<String, dynamic> status = {
    'enabled': true,
    'config': const PomodoroConfig().toMap(),
  };

  Map<String, dynamic> get config => status['config'] as Map<String, dynamic>;

  List<String> get names => calls.map((c) => c.method).toList();

  void session(String phase,
      {String strictness = 'STRICT',
      int index = 0,
      int? coolDownMs,
      int? emergencyMs}) {
    status['session'] = {
      'config': {...config, 'strictness': strictness},
      'phase': phase,
      'index': index,
      'remainingMs': 754000,
      'durationMs': 1500000,
      'focusNumber': 2,
      'focusTotal': 6,
      'focusDone': 1,
      if (coolDownMs != null) 'exitCoolDownMs': coolDownMs,
      if (emergencyMs != null) 'emergencyLeftMs': emergencyMs,
    };
  }

  Future<Object?> handle(MethodCall c) async {
    calls.add(c);
    switch (c.method) {
      case 'pomodoroStatus':
        return jsonEncode(status);
      case 'pomodoroSaveConfig':
        status['config'] = jsonDecode(c.arguments as String);
        return true;
      case 'pomodoroSetEnabled':
        status['enabled'] = c.arguments;
        return true;
      case 'pomodoroStart':
        session('FOCUS');
        return 'ok';
      case 'pomodoroRequestExit':
        (status['session'] as Map)['exitCoolDownMs'] = 60000;
        return true;
      case 'pomodoroCancelExit':
        (status['session'] as Map).remove('exitCoolDownMs');
        return true;
      case 'pomodoroConfirmExit':
        if (c.arguments != 'می‌خواهم تمرکزم را رها کنم') return 'phrase';
        status.remove('session');
        return 'ok';
      case 'pomodoroUseEmergency':
        final left = status['emergencyPasses'] as int? ?? 3;
        if (left <= 0) return 'noPass';
        status['emergencyPasses'] = left - 1;
        (status['session'] as Map)['emergencyLeftMs'] = 300000;
        return 'ok';
      case 'pomodoroEndEmergency':
        (status['session'] as Map).remove('emergencyLeftMs');
        return true;
      case 'pomodoroSkipBreak':
        session('FOCUS', index: 2);
        return true;
      case 'pomodoroEndFlexible':
      case 'pomodoroClearResult':
        status.remove('session');
        status.remove('result');
        return true;
      case 'getDeviceAppsInfo':
        return [
          for (final app in apps.entries)
            {
              'appName': app.value,
              'packageName': app.key,
              'appIcon': icon,
              'isImpSysApp': false,
            }
        ];
    }
    if (c.method.startsWith('getAndAsk')) return granted;
    return true;
  }
}

late FakeAndroid android;

void screenSize(WidgetTester t, Size size) {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
}

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> pumpScreen(WidgetTester t, Widget home,
    {double scale = 1, String lang = 'fa'}) async {
  await t.pumpWidget(RepaintBoundary(
      key: boundary,
      child: ProviderScope(
          child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale(lang),
              builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(scale),
                      disableAnimations: true),
                  child: child!),
              home: home))));
  await settle(t);
}

Future<void> shot(WidgetTester t, String name) async {
  if (preview.isEmpty) return;
  await t.pump();
  final box = t.renderObject<RenderRepaintBoundary>(find.byKey(boundary));
  await t.runAsync(() async {
    final img = await box.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    File('$preview/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    img.dispose();
  });
}

/// Scrolls the whole list so every lazily built card is laid out.
Future<void> scrollThrough(WidgetTester t, {String? name}) async {
  final list = find.byType(ListView).first;
  for (var i = 0; i < 14; i++) {
    expect(t.takeException(), isNull);
    if (name != null && i < 5) await shot(t, '$name-$i');
    await t.drag(list, const Offset(0, -420));
    await t.pump(const Duration(milliseconds: 100));
  }
  expect(t.takeException(), isNull);
}

Future<void> reveal(WidgetTester t, Finder finder) async {
  await t.scrollUntilVisible(finder, 200,
      scrollable: find.byType(Scrollable).first);
  await t.ensureVisible(finder);
  await t.pump(const Duration(milliseconds: 100));
}

Future<void> close(WidgetTester t) async {
  // Let the focus mode provider finish its delayed start up first.
  await t.pump(const Duration(seconds: 2));
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 2));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    if (Platform.isLinux) {
      open.overrideFor(
          OperatingSystem.linux, () => DynamicLibrary.open('libsqlite3.so.0'));
    }
    final fonts = FontLoader('Vazirmatn');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      fonts.addFont(rootBundle.load('assets/fonts/Vazirmatn-$weight.ttf'));
    }
    await fonts.load();
    await (FontLoader('MaterialIcons')
          ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
        .load();
    for (final style in ['Regular', 'Filled']) {
      await (FontLoader(
              'packages/fluentui_system_icons/FluentSystemIcons-$style')
            ..addFont(rootBundle.load(
                'packages/fluentui_system_icons/fonts/FluentSystemIcons-$style.ttf')))
          .load();
    }
  });

  setUp(() {
    android = FakeAndroid();
    messenger.setMockMethodCallHandler(channel, android.handle);
    DriftDbService.instance.driftDb = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(channel, null);
    await DriftDbService.instance.driftDb.close();
  });

  test('the status document written by Android is understood', () {
    // Produced by PomodoroBridge in the Android unit tests
    final status = PomodoroStatus.fromMap(jsonDecode(
            File('test/fixtures/pomodoro_status.json').readAsStringSync())
        as Map<String, dynamic>);
    expect(status.enabled, isTrue);
    expect(status.todayRounds, 1);
    expect(status.todayMinutes, 25);
    final session = status.session!;
    expect(session.phase, PomodoroPhase.shortBreak);
    expect(session.index, 1);
    expect(session.remaining, const Duration(minutes: 3));
    expect(session.duration, const Duration(minutes: 5));
    expect(session.focusTotal, 6);
    expect(session.exitCoolDown, const Duration(seconds: 60));
    expect(session.emergencyLeft, const Duration(minutes: 5));
    expect(status.emergencyPasses, 2);
    expect(session.config.breakAllowedApps, ['org.telegram.messenger']);
    expect(session.config.strictness, PomodoroStrictness.strict);
    expect(session.config.segments.length, 11);
  });

  test('the long break replaces the short one after the third round', () {
    const config = PomodoroConfig();
    final phases = config.segments.map((s) => s.phase).toList();
    expect(phases.length, 11);
    expect(phases.sublist(0, 7), [
      PomodoroPhase.focus,
      PomodoroPhase.shortBreak,
      PomodoroPhase.focus,
      PomodoroPhase.shortBreak,
      PomodoroPhase.focus,
      PomodoroPhase.longBreak,
      PomodoroPhase.focus,
    ]);
    expect(phases.last, PomodoroPhase.focus);
    expect(config.blockDuration, const Duration(minutes: 85));
    expect(config.total, const Duration(minutes: 185));
    // Plans saved by the previous build still carry the removed option
    final saved = PomodoroConfig.fromMap({'breakBeforeLongBreak': true});
    expect(saved.total, const Duration(minutes: 185));
  });

  test('config stays inside limits and break apps must be locked apps', () {
    final config = const PomodoroConfig().copyWith(
      focusMinutes: 999,
      shortBreakMinutes: 0,
      roundsPerSet: 99,
      lockedApps: ['a', 'b'],
      breakAllowedApps: ['b', 'c'],
    );
    expect(config.focusMinutes, 120);
    expect(config.shortBreakMinutes, 1);
    expect(config.roundsPerSet, 8);
    expect(config.breakAllowedApps, ['b']);
    expect(config.copyWith(lockedApps: ['a']).breakAllowedApps, isEmpty);
    final again = PomodoroConfig.fromMap(
        jsonDecode(jsonEncode(config.toMap())) as Map<String, dynamic>);
    expect(again.toMap(), config.toMap());
  });

  for (final size in [const Size(390, 844), const Size(320, 568)]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('setup fits ${size.width}x${size.height} at $scale',
          (t) async {
        screenSize(t, size);
        android.status['config'] = const PomodoroConfig().copyWith(
          lockedApps: apps.keys.toList(),
          breakAllowedApps: ['org.telegram.messenger'],
        ).toMap();
        android.status['stats'] = {'rounds': 4, 'minutes': 100};
        android.status['result'] = {
          'completed': true,
          'focusDone': 6,
          'focusTotal': 6,
        };
        await pumpScreen(t, const PomodoroScreen(), scale: scale);
        expect(t.takeException(), isNull);
        expect(Directionality.of(t.element(find.byType(PomodoroScreen))),
            TextDirection.rtl);
        expect(find.text('شروع تمرکز'), findsOneWidget);
        await scrollThrough(t,
            name: size.width == 390 && scale == 1.0 ? 'setup' : null);
        expect(find.textContaining('پارسا'), findsNothing);
        await close(t);
      });

      for (final phase in ['FOCUS', 'SHORT_BREAK', 'LONG_BREAK']) {
        testWidgets('$phase screen fits ${size.width}x${size.height} at $scale',
            (t) async {
          screenSize(t, size);
          android.status['config'] = const PomodoroConfig().copyWith(
            lockedApps: apps.keys.toList(),
            breakAllowedApps: ['org.telegram.messenger'],
          ).toMap();
          android.session(phase,
              index: phase == 'FOCUS'
                  ? 2
                  : phase == 'SHORT_BREAK'
                      ? 1
                      : 6);
          await pumpScreen(t, const PomodoroScreen(), scale: scale);
          expect(t.takeException(), isNull);
          if (scale == 1.0 || scale == 2.0 && size.width == 320) {
            await shot(t, 'active-$phase-${size.width.toInt()}-$scale');
          }
          await reveal(t, find.text('۱۲:۳۴'));
          await scrollThrough(t);
          await close(t);
        });
      }
    }
  }

  testWidgets('master switch turns the feature off and on', (t) async {
    screenSize(t, const Size(390, 844));
    await pumpScreen(t, const PomodoroScreen());
    await t.tap(find.byType(Switch).first);
    await settle(t);
    expect(android.status['enabled'], isFalse);
    expect(find.text('روشن کردن'), findsOneWidget);
    expect(find.text('شروع تمرکز'), findsNothing);
    await shot(t, 'off');
    await t.tap(find.text('روشن کردن'));
    await settle(t);
    expect(android.status['enabled'], isTrue);
    expect(find.text('شروع تمرکز'), findsOneWidget);
    await close(t);
  });

  testWidgets('switch cannot end a strict session', (t) async {
    screenSize(t, const Size(390, 844));
    android.session('FOCUS');
    await pumpScreen(t, const PomodoroScreen());
    await t.tap(find.byType(Switch).first);
    await settle(t);
    expect(android.names, isNot(contains('pomodoroSetEnabled')));
    expect(android.status['session'], isNotNull);
    await close(t);
  });

  testWidgets('start needs locked apps', (t) async {
    screenSize(t, const Size(390, 844));
    await pumpScreen(t, const PomodoroScreen());
    await t.tap(find.text('شروع تمرکز'));
    await settle(t);
    expect(android.names, isNot(contains('pomodoroStart')));
    expect(find.byType(SnackBar), findsOneWidget);
    await close(t);
  });

  testWidgets('start asks for confirmation and sends the plan', (t) async {
    screenSize(t, const Size(390, 844));
    android.status['config'] = const PomodoroConfig()
        .copyWith(lockedApps: ['com.instagram.android']).toMap();
    await pumpScreen(t, const PomodoroScreen());
    await t.tap(find.text('شروع تمرکز'));
    await settle(t);
    expect(find.byType(AlertDialog), findsOneWidget);
    await shot(t, 'confirm');
    await t.tap(find.byType(FilledButton).last);
    await settle(t);
    final start = android.calls.singleWhere((c) => c.method == 'pomodoroStart');
    final sent = jsonDecode(start.arguments as String) as Map<String, dynamic>;
    expect(sent['focusMinutes'], 25);
    expect(sent['roundsPerSet'], 3);
    expect(sent['lockedApps'], ['com.instagram.android']);
    expect(find.text('۱۲:۳۴'), findsWidgets);
    await close(t);
  });

  testWidgets('missing permissions open the checklist instead', (t) async {
    screenSize(t, const Size(390, 844));
    android.granted = false;
    android.status['config'] = const PomodoroConfig()
        .copyWith(lockedApps: ['com.instagram.android']).toMap();
    await pumpScreen(t, const PomodoroScreen(), scale: 1.3);
    await t.tap(find.text('شروع تمرکز'));
    await settle(t);
    expect(android.names, isNot(contains('pomodoroStart')));
    expect(find.text('فعال کن'), findsWidgets);
    expect(t.takeException(), isNull);
    await shot(t, 'permissions');
    await close(t);
  });

  testWidgets('presets, steppers and strictness are saved', (t) async {
    screenSize(t, const Size(390, 844));
    await pumpScreen(t, const PomodoroScreen());
    await t.tap(find.textContaining('عمیق'));
    await settle(t);
    expect(android.config['focusMinutes'], 50);
    await t.tap(find.textContaining('کلاسیک'));
    await settle(t);
    expect(android.config['focusMinutes'], 25);
    await reveal(t, find.byTooltip('+ تمرکز'));
    await t.tap(find.byTooltip('+ تمرکز'));
    await settle(t);
    expect(android.config['focusMinutes'], 30);
    await t.tap(find.byTooltip('− تمرکز'));
    await settle(t);
    expect(android.config['focusMinutes'], 25);
    await reveal(t, find.text('آهنین'));
    await t.tap(find.text('آهنین'));
    await settle(t);
    expect(android.config['strictness'], 'IRON');
    expect(t.takeException(), isNull);
    await close(t);
  });

  testWidgets('locked and break apps are picked from sheets', (t) async {
    screenSize(t, const Size(390, 844));
    await pumpScreen(t, const PomodoroScreen());
    await reveal(t, find.text('قفل در زمان تمرکز'));
    await t.tap(find.text('قفل در زمان تمرکز'));
    await settle(t);
    await shot(t, 'locked-sheet');
    await t.tap(find.text('Instagram'));
    await settle(t);
    await t.tap(find.text('Telegram'));
    await settle(t);
    expect(android.config['lockedApps'],
        ['com.instagram.android', 'org.telegram.messenger']);
    Navigator.of(t.element(find.text('Telegram').first)).pop();
    await settle(t);
    await reveal(t, find.text('آزاد در استراحت'));
    await t.tap(find.text('آزاد در استراحت'));
    await settle(t);
    await shot(t, 'break-sheet');
    await t.tap(find.text('Telegram').last);
    await settle(t);
    expect(android.config['breakAllowedApps'], ['org.telegram.messenger']);
    expect(t.takeException(), isNull);
    await close(t);
  });

  testWidgets('giving up a strict session needs the waiting time and the phrase',
      (t) async {
    screenSize(t, const Size(390, 844));
    android.session('FOCUS');
    await pumpScreen(t, const PomodoroScreen());
    await reveal(t, find.text('رها کردن جلسه'));
    await t.tap(find.text('رها کردن جلسه'));
    await settle(t);
    expect(android.names, contains('pomodoroRequestExit'));
    expect(find.byType(TextField), findsNothing);
    await shot(t, 'exit-wait');
    (android.status['session'] as Map)['exitCoolDownMs'] = 0;
    await t.pump(const Duration(seconds: 1));
    await settle(t);
    await reveal(t, find.byType(TextField));
    await t.enterText(find.byType(TextField), 'بسه');
    await reveal(t, find.text('پایان جلسه'));
    await t.tap(find.text('پایان جلسه'));
    await settle(t);
    expect(android.status['session'], isNotNull);
    expect(find.textContaining('درست نیست'), findsOneWidget);
    await reveal(t, find.byType(TextField));
    await t.enterText(find.byType(TextField), 'می‌خواهم تمرکزم را رها کنم');
    await reveal(t, find.text('پایان جلسه'));
    await t.tap(find.text('پایان جلسه'));
    await settle(t);
    expect(android.status.containsKey('session'), isFalse);
    expect(find.text('شروع تمرکز'), findsOneWidget);
    await close(t);
  });

  testWidgets('iron mode offers no way out', (t) async {
    screenSize(t, const Size(390, 844));
    android.session('FOCUS', strictness: 'IRON');
    await pumpScreen(t, const PomodoroScreen());
    await scrollThrough(t);
    expect(find.text('رها کردن جلسه'), findsNothing);
    expect(find.text('پایان جلسه'), findsNothing);
    await close(t);
  });

  for (final strictness in ['FLEXIBLE', 'STRICT', 'IRON']) {
    testWidgets('$strictness sessions offer the emergency pass', (t) async {
      screenSize(t, const Size(390, 844));
      android.status['config'] = const PomodoroConfig()
          .copyWith(lockedApps: ['com.instagram.android']).toMap();
      android.session('FOCUS', strictness: strictness);
      await pumpScreen(t, const PomodoroScreen());
      final button = find.text('خروج اضطراری ۵ دقیقه‌ای (۳ از ۳)');
      await reveal(t, button);
      await t.tap(button);
      await settle(t);
      expect(android.names, isNot(contains('pomodoroUseEmergency')));
      await shot(t, 'pass-dialog-$strictness');
      await t.tap(find.text('استفاده از سهمیه'));
      await settle(t);
      expect(android.names, contains('pomodoroUseEmergency'));
      final again = find.text('قفل دوباره و برگشت به تمرکز');
      await t.scrollUntilVisible(again, -200,
          scrollable: find.byType(Scrollable).first);
      await settle(t);
      expect(find.text('۰۵:۰۰'), findsOneWidget);
      expect(find.textContaining('خروج اضطراری ۵'), findsNothing);
      await shot(t, 'pass-active-$strictness');
      await t.tap(again);
      await settle(t);
      expect(android.names, contains('pomodoroEndEmergency'));
      await reveal(t, find.text('خروج اضطراری ۵ دقیقه‌ای (۲ از ۳)'));
      await close(t);
    });
  }

  testWidgets('no emergency pass is left after the third one', (t) async {
    screenSize(t, const Size(390, 844));
    android.status['emergencyPasses'] = 0;
    android.status['config'] = const PomodoroConfig()
        .copyWith(lockedApps: ['com.instagram.android']).toMap();
    android.session('FOCUS');
    await pumpScreen(t, const PomodoroScreen());
    final button = find.text('خروج اضطراری ۵ دقیقه‌ای (۰ از ۳)');
    await reveal(t, button);
    await t.tap(button);
    await settle(t);
    expect(find.byType(AlertDialog), findsNothing);
    expect(android.names, isNot(contains('pomodoroUseEmergency')));
    expect(find.textContaining('تمام شده'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await settle(t);
    await close(t);
  });

  testWidgets('flexible mode ends after confirmation', (t) async {
    screenSize(t, const Size(390, 844));
    android.session('FOCUS', strictness: 'FLEXIBLE');
    await pumpScreen(t, const PomodoroScreen());
    await reveal(t, find.text('پایان جلسه'));
    await t.tap(find.text('پایان جلسه'));
    await settle(t);
    await t.tap(find.widgetWithText(FilledButton, 'پایان جلسه'));
    await settle(t);
    expect(android.names, contains('pomodoroEndFlexible'));
    await close(t);
  });

  testWidgets('a break can be skipped back to focus', (t) async {
    screenSize(t, const Size(390, 844));
    android.session('SHORT_BREAK', index: 1);
    await pumpScreen(t, const PomodoroScreen());
    await reveal(t, find.text('برگشتم سر کار'));
    await t.tap(find.text('برگشتم سر کار'));
    await settle(t);
    expect(android.names, contains('pomodoroSkipBreak'));
    await close(t);
  });

  testWidgets('entry card follows the master switch', (t) async {
    screenSize(t, const Size(390, 844));
    await pumpScreen(
        t, const Scaffold(body: Column(children: [PomodoroEntryCard()])));
    expect(find.text('پومودورو'), findsOneWidget);
    await shot(t, 'entry');
    await close(t);
    android.status['enabled'] = false;
    await pumpScreen(
        t, const Scaffold(body: Column(children: [PomodoroEntryCard()])));
    expect(find.text('پومودورو'), findsNothing);
    await close(t);
  });
}
