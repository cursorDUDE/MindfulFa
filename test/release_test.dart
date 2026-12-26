import 'dart:io';
import 'package:mindful/ui/common/flip_countdown_text.dart';
import 'package:mindful/ui/common/sliver_tabs_bottom_padding.dart';
import 'package:mindful/ui/screens/home/dashboard/channel_invite.dart';
import 'package:mindful/ui/screens/active_session/timer_progress_clock.dart';

import 'dart:ffi' show DynamicLibrary;
import 'package:sqlite3/open.dart';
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
import 'package:mindful/core/services/method_channel_service.dart';
import 'package:mindful/core/services/crash_log_service.dart';
import 'package:mindful/l10n/generated/app_localizations.dart';
import 'package:mindful/mindful_app.dart';
import 'package:mindful/ui/screens/change_logs/data/change_logs_data.dart';
import 'package:mindful/models/permissions_model.dart';
import 'package:mindful/ui/onboarding/onboarding_screen.dart';
import 'package:mindful/ui/screens/settings/about/contributors_card.dart';
import 'package:mindful/ui/screens/settings/settings_screen.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mindful/ui/common/default_fab_button.dart';
import 'package:mindful/ui/common/scaffold_shell.dart';

const channel = MethodChannel('com.mindful.android.methodchannel.fg');
const preview = String.fromEnvironment('PREVIEW_DIR');
const key = ValueKey('screen');
final messenger =
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
final calls = <String>[];
bool fail = false;

Future<Object?> android(MethodCall c) async {
  calls.add(c.method);
  if (c.method == 'getDeviceInfo') {
    if (fail) throw PlatformException(code: 'unavailable');
    return {'sdkVersion': 34, 'mindfulVersion': 'v1.3.0'};
  }
  if (c.method.startsWith('getAndAsk')) return false;
  if (c.method == 'updateLocale') return true;
  throw UnsupportedError(c.method);
}

void screenSize(WidgetTester t, Size size) {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
}

Future<void> shot(WidgetTester t, String name) async {
  if (preview.isEmpty) return;
  await t.pump();
  final box = t.renderObject<RenderRepaintBoundary>(find.byKey(key));
  await t.runAsync(() async {
    final img = await box.toImage(pixelRatio: 1.5);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    File('$preview/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    img.dispose();
  });
}

Widget shell(Widget home,
        {double scale = 1, bool dark = false, String lang = 'fa'}) =>
    RepaintBoundary(
        key: key,
        child: ProviderScope(
            child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: dark
                    ? AppTheme.darkTheme(isAmoled: false)
                    : AppTheme.lightTheme(),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: Locale(lang),
                builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                        textScaler: TextScaler.linear(scale),
                        disableAnimations: true),
                    child: child!),
                home: home)));
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    // Linux CI images often provide the runtime soname without a dev symlink.
    if (Platform.isLinux) {
      open.overrideFor(
          OperatingSystem.linux, () => DynamicLibrary.open('libsqlite3.so.0'));
    }
    await (FontLoader('packages/fluentui_system_icons/FluentSystemIcons-Filled')
          ..addFont(rootBundle.load(
              'packages/fluentui_system_icons/fonts/FluentSystemIcons-Filled.ttf')))
        .load();
    final fonts = FontLoader('Vazirmatn');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      fonts.addFont(rootBundle.load('assets/fonts/Vazirmatn-$weight.ttf'));
    }
    await fonts.load();
    await (FontLoader('MaterialIcons')
          ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
        .load();
    await (FontLoader(
            'packages/fluentui_system_icons/FluentSystemIcons-Regular')
          ..addFont(rootBundle.load(
              'packages/fluentui_system_icons/fonts/FluentSystemIcons-Regular.ttf')))
        .load();
  });
  setUp(() async {
    fail = false;
    calls.clear();
    messenger.setMockMethodCallHandler(channel, android);
    DriftDbService.instance.driftDb = AppDatabase(NativeDatabase.memory());
    await MethodChannelService.instance.init();
    calls.clear();
  });
  tearDown(() async {
    messenger.setMockMethodCallHandler(channel, null);
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    await DriftDbService.instance.driftDb.close();
  });
  test(
      'fresh SQLite DB, Persian defaults, settings and parental lock survive writes',
      () async {
    final dao = DriftDbService.instance.driftDb.uniqueRecordsDao;
    final original = await dao.loadMindfulSettings();
    expect(original.isOnboardingDone, isFalse);
    expect(original.localeCode, 'fa');
    await dao.saveMindfulSettings(
        original.copyWith(username: 'پارسا', isOnboardingDone: true));
    expect((await dao.loadMindfulSettings()).username, 'پارسا');
    final controls = await dao.loadParentalControls();
    await dao.saveParentalControls(controls.copyWith(protectedAccess: true));
    expect((await dao.loadParentalControls()).protectedAccess, isTrue);
    expect((await dao.loadMindfulSettings()).isOnboardingDone, isTrue);
  });
  test(
      'permission gate is closed until all four essential permissions are granted',
      () {
    expect(const PermissionsModel().hasEssentialPermissions, isFalse);
    const complete = PermissionsModel(
        haveUsageAccessPermission: true,
        haveDisplayOverlayPermission: true,
        haveNotificationPermission: true,
        haveAlarmsPermission: true);
    expect(complete.hasEssentialPermissions, isTrue);
    for (final partial in [
      complete.copyWith(haveUsageAccessPermission: false),
      complete.copyWith(haveDisplayOverlayPermission: false),
      complete.copyWith(haveNotificationPermission: false),
      complete.copyWith(haveAlarmsPermission: false)
    ]) {
      expect(partial.hasEssentialPermissions, isFalse);
    }
  });
  test('error reporting tolerates a closed database', () async {
    await DriftDbService.instance.driftDb.close();
    await CrashLogService.instance
        .recordCrashError('expected test error', 'trace');
  });
  test('Persian changelog includes this build without replacing English', () {
    final data = ChangeLogsData();
    final notes =
        data.getFormattedChangeLogs(persian: true).whereType<ChangeLog>();
    expect(notes.first.label, 'پومودوروی سخت‌گیرانه');
    expect(
        notes.every((item) => RegExp(r'[آ-ی]').hasMatch(item.label)), isTrue);
    expect(data.getFormattedChangeLogs().whereType<ChangeLog>().first.label,
        'Strict Pomodoro');
  });
  test('countdown boundaries and localization', () {
    for (final entry in {
      -1: '۰۰:۰۰',
      0: '۰۰:۰۰',
      59: '۰۰:۵۹',
      60: '۰۱:۰۰',
      3599: '۵۹:۵۹',
      3600: '۰۱:۰۰:۰۰',
      5276: '۰۱:۲۷:۵۶',
      360001: '۱۰۰:۰۰:۰۱'
    }.entries) {
      expect(
          FlipCountdownText.format(Duration(seconds: entry.key), persian: true),
          entry.value);
    }
    expect(
        FlipCountdownText.format(const Duration(seconds: 60),
            persian: false, alwaysShowMinutes: false),
        '01:00');
    expect(
        FlipCountdownText.format(const Duration(seconds: 9),
            persian: false, alwaysShowMinutes: false),
        '09');
    expect(AppTheme.persianColorNames.keys.toSet(),
        AppTheme.materialColors.keys.toSet());
  });
  for (final scale in [1.0, 2.0]) {
    testWidgets('Persian countdown updates atomically at scale $scale',
        (t) async {
      screenSize(t, const Size(320, 440));
      for (final entry in {
        5276: '۰۱:۲۷:۵۶',
        5275: '۰۱:۲۷:۵۵',
        3600: '۰۱:۰۰:۰۰',
        3599: '۵۹:۵۹'
      }.entries) {
        await t.pumpWidget(shell(
            Scaffold(
                body: Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
              const TimerProgressClock(progress: 97.7),
              const SizedBox(height: 16),
              FlipCountdownText(duration: Duration(seconds: entry.key)),
              const SizedBox(height: 28),
              const PersianEditionFooter(),
            ]))),
            scale: scale));
        await t.pump(const Duration(milliseconds: 80));
        final text = find.text(entry.value);
        expect(t.widget<Text>(text).textDirection, TextDirection.ltr);
        expect(
            find.descendant(
                of: find.byType(FlipCountdownText),
                matching: find.byType(Text)),
            findsOneWidget);
        expect(t.getTopLeft(text).dx, greaterThanOrEqualTo(-0.01));
        expect(t.getTopRight(text).dx, lessThanOrEqualTo(320.01));
        expect(find.text('ساخته‌شده با ❤️'), findsOneWidget);
        expect(t.takeException(), isNull);
        if (entry.key == 5276) {
          await t.pumpAndSettle();
          await shot(t, 'timer-$scale');
        }
      }
    });
  }
  for (final action in [
    'فعلاً نه',
    'دیگر نشان نده',
    'دیدن کانال تلگرام',
    'not due',
    'offline'
  ]) {
    testWidgets('channel invite respects $action', (t) async {
      screenSize(t, const Size(320, 600));
      final events = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (c) async {
        events.add(c);
        if (c.method == 'claimChannelInvite') return action != 'not due';
        if (c.method == 'launchUrl') return action != 'offline';
        return true;
      });
      await t.pumpWidget(shell(
          const Scaffold(
              body: Center(
                  child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: ChannelInvite()))),
          scale: action == 'دیگر نشان نده' ? 1.5 : 1.0));
      await t.pumpAndSettle();
      expect(events.where((c) => c.method == 'launchUrl'), isEmpty);
      if (action == 'not due') {
        expect(find.text('خبرهای مایندفول فارسی'), findsNothing);
        return;
      }
      if (action == 'فعلاً نه') {
        await shot(t, 'invite');
        await t.tap(find.byTooltip(action));
      } else {
        await t
            .tap(find.text(action == 'offline' ? 'دیدن کانال تلگرام' : action));
      }
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      final links = events.where((c) => c.method == 'launchUrl');
      if (action == 'دیدن کانال تلگرام' || action == 'offline') {
        expect(links.single.arguments, 'https://t.me/ParsaExeChannel');
      } else {
        expect(links, isEmpty);
      }
      expect(events.any((c) => c.method == 'hideChannelInvite'),
          action != 'فعلاً نه' && action != 'offline');
      expect(find.text('خبرهای مایندفول فارسی'),
          action == 'offline' ? findsOneWidget : findsNothing);
    });
  }
  for (final retry in [false, true]) {
    testWidgets(
        'app cold start: ${retry ? "native failure and retry" : "new install"}',
        (t) async {
      screenSize(t, const Size(390, 844));
      fail = retry;
      await t.pumpWidget(const RepaintBoundary(
          key: key, child: ProviderScope(child: MindfulApp())));
      for (int i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      if (retry) {
        expect(find.text('تلاش دوباره'), findsOneWidget);
        expect(find.byType(OnboardingScreen), findsNothing);
        await shot(t, 'retry');
        fail = false;
        await t.tap(find.text('تلاش دوباره'));
        for (int i = 0; i < 15; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
      }
      expect(t.takeException(), isNull);
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(calls.where((x) => x.startsWith('getAndAsk')).length, 10);
      expect(calls.where((x) => x == 'updateLocale').length, 1);
      expect(Directionality.of(t.element(find.byType(OnboardingScreen))),
          TextDirection.rtl);
      await t.pumpWidget(const SizedBox());
    });
  }
  testWidgets(
      'returning user with revoked permission goes directly to permissions',
      (t) async {
    screenSize(t, const Size(360, 740));
    final dao = DriftDbService.instance.driftDb.uniqueRecordsDao;
    await dao.saveMindfulSettings(
        (await dao.loadMindfulSettings()).copyWith(isOnboardingDone: true));
    await t.pumpWidget(const ProviderScope(child: MindfulApp()));
    for (int i = 0; i < 14; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('دسترسی‌های برنامه'), findsOneWidget);
    expect(find.text('رد کردن'), findsNothing);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('protected access cannot skip the authentication gate',
      (t) async {
    screenSize(t, const Size(360, 740));
    final dao = DriftDbService.instance.driftDb.uniqueRecordsDao;
    await dao.saveParentalControls(
        (await dao.loadParentalControls()).copyWith(protectedAccess: true));
    await t.pumpWidget(const ProviderScope(child: MindfulApp()));
    for (int i = 0; i < 15; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('باز کردن قفل'), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  });
  for (final viewport in [
    const Size(390, 844),
    const Size(320, 568),
    const Size(740, 360)
  ]) {
    testWidgets('all onboarding pages, back, skip, blocked finish $viewport',
        (t) async {
      screenSize(t, viewport);
      final normal = viewport.width == 390;
      await t.pumpWidget(const MaterialApp(home: Scaffold()));
      final context = t.element(find.byType(Scaffold));
      await t.runAsync(() async {
        for (var page = 1; page <= 4; page++) {
          await precacheImage(
              AssetImage('assets/illustrations/onboarding_$page.png'), context);
        }
      });
      await t.pumpWidget(shell(const OnboardingScreen(isOnboardingDone: false),
          scale: normal ? 1 : 1.45, dark: !normal));
      await t.pumpAndSettle();
      for (int page = 1; page <= 4; page++) {
        if (normal) await shot(t, 'intro$page');
        expect(t.takeException(), isNull);
        if (page == 4) break;
        await t.tap(find.byIcon(Icons.arrow_forward_rounded));
        await t.pumpAndSettle();
      }
      expect(
          t
              .widget<FilledButton>(
                  find.widgetWithText(FilledButton, 'پایان راه‌اندازی'))
              .onPressed,
          isNull);
      await t.tap(find.byIcon(Icons.arrow_back_rounded));
      await t.pumpAndSettle();
      expect(find.text('رد کردن'), findsOneWidget);
      await t.tap(find.text('رد کردن'));
      await t.pumpAndSettle();
      expect(find.text('پایان راه‌اندازی'), findsOneWidget);
    });
  }
  for (final dark in [false, true]) {
    testWidgets(
        'contributors credit and clipboard ${dark ? "dark large text" : "light"}',
        (t) async {
      String? copied;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = call.arguments['text'];
        return null;
      });
      screenSize(t, Size(dark ? 320 : 390, 680));
      await t.pumpWidget(shell(
          const Scaffold(
              body: Center(
                  child: Padding(
                      padding: EdgeInsets.all(12), child: ContributorsCard()))),
          dark: dark,
          scale: dark ? 1.5 : 1));
      await t.pumpAndSettle();
      expect(find.text('Parsa'), findsOneWidget);
      expect(find.text('Pawan Nagar'), findsOneWidget);
      expect(t.widget<Text>(find.text('@Im_troller')).textDirection,
          TextDirection.ltr);
      if (dark) await shot(t, 'credit-dark');
      await t.tap(find.text('@Im_troller'));
      await t.pump();
      expect(copied, '@Im_troller');
      expect(find.text('شناسه کپی شد'), findsOneWidget);
    });
  }
  for (final landscape in [false, true]) {
    testWidgets(
        'Android system buttons and RTL tabs stay separate: landscape=$landscape',
        (t) async {
      final size = landscape ? const Size(740, 360) : const Size(360, 675);
      screenSize(t, size);
      final insets = landscape
          ? const FakeViewPadding(right: 48)
          : const FakeViewPadding(bottom: 48);
      t.view.viewPadding = insets;
      t.view.padding = insets;
      addTearDown(t.view.resetPadding);
      addTearDown(t.view.resetViewPadding);
      await t.pumpWidget(shell(ScaffoldShell(canGoBack: false, items: [
        for (final name in ['داشبورد', 'آمار', 'اعلان‌ها', 'حالت خواب'])
          NavbarItem(
              titleText: name,
              icon: Icons.home_outlined,
              filledIcon: Icons.home,
              sliverBody: Center(child: Text('صفحه $name'))),
      ])));
      await t.pumpAndSettle();
      final bar = find.byType(GlassTabBar);
      final bounds = t.getRect(bar);
      expect(bounds.right, lessThanOrEqualTo(size.width - insets.right));
      expect(bounds.bottom, lessThanOrEqualTo(size.height - insets.bottom));
      final last = find.descendant(of: bar, matching: find.text('حالت خواب'));
      expect(t.getCenter(last).dx, lessThan(bounds.center.dx));
      await t.tap(last);
      await t.pumpAndSettle();
      expect(find.text('صفحه حالت خواب'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
  testWidgets('primary glass action has readable tint and remains tappable',
      (t) async {
    var pressed = false;
    screenSize(t, const Size(320, 568));
    await t.pumpWidget(shell(
        Scaffold(
            floatingActionButton: DefaultFabButton(
                label: 'شروع تمرکز',
                icon: Icons.home,
                onPressed: () => pressed = true)),
        scale: 1.5));
    await t.pumpAndSettle();
    final btn = t.widget<GlassButton>(find.byType(GlassButton));
    expect(btn.style, GlassButtonStyle.prominent);
    final bg =
        Color.alphaBlend(btn.tintColor!, Colors.white).computeLuminance();
    final fg = t
        .widget<Text>(find.text('شروع تمرکز'))
        .style!
        .color!
        .computeLuminance();
    expect((fg + 0.05) / (bg + 0.05), greaterThanOrEqualTo(4.5));
    await t.tap(find.text('شروع تمرکز'));
    await t.pumpAndSettle();
    expect(pressed, isTrue);
    expect(t.takeException(), isNull);
  });
  testWidgets('real settings screen opens About tab in Persian', (t) async {
    screenSize(t, const Size(390, 844));
    await t.pumpWidget(shell(const SettingsScreen(initialTabIndex: 2)));
    for (int i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(t.takeException(), isNull);
    expect(find.text('Parsa'), findsOneWidget);
    await shot(t, 'about');
    await t.pumpWidget(const SizedBox());
  });
}
