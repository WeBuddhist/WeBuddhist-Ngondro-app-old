import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/l10n/generated/app_localizations.dart';
import 'package:flutter_pecha/core/storage/preferences_service.dart';
import 'package:flutter_pecha/core/storage/storage_keys.dart';
import 'package:flutter_pecha/core/theme/font_config.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/mala/presentation/providers/mala_providers.dart';
import 'package:flutter_pecha/features/mala/presentation/services/mala_sound_player.dart';
import 'package:flutter_pecha/features/practice_count/domain/hands_free_settings.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/hands_free/hands_free_background.dart';
import 'package:flutter_pecha/features/practice_count/presentation/hands_free/hands_free_ring.dart';
import 'package:flutter_pecha/features/refuge/domain/refuge_prayer.dart';
import 'package:flutter_pecha/features/refuge/presentation/screens/refuge_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../four_thoughts/four_thoughts_harness.dart' show FakeBell;

class _FakeClick extends MalaSoundPlayer {
  int clicks = 0;

  @override
  void play() => clicks++;
}

class _FakeBackground implements HandsFreeBackground {
  bool isOn = false;
  VoidCallback? stopFromOutside;

  @override
  void start({required String title, required VoidCallback onStopped}) {
    isOn = true;
    stopFromOutside = onStopped;
  }

  @override
  void stop() => isOn = false;

  @override
  void dispose() {}
}

void main() {
  late FakeBell bell;
  late _FakeBackground background;
  late _FakeClick click;
  final now = DateTime(2026, 12, 28, 9);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesService.instance.clear();
    bell = FakeBell();
    background = _FakeBackground();
    click = _FakeClick();
    await SharedPreferencesService.instance.set(
      StorageKeys.refugeCount,
      const PracticeCount(goal: 100000, total: 1200).at(now).add(27).encode(),
    );
  });

  PracticeCount stored() => PracticeCount.decode(
    SharedPreferencesService.instance.getSync<String>(StorageKeys.refugeCount),
  );

  Finder button(String label) => find.widgetWithText(FourThoughtsButton, label);

  // The ring keeps drawing, so nothing ever settles.
  Future<void> wait(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
  }

  Future<void> open(
    WidgetTester tester, {
    double textScale = 1,
    Size size = const Size(360, 820),
    Locale locale = const Locale('en'),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          fourThoughtsClockProvider.overrideWithValue(() => now),
          fourThoughtsBellProvider.overrideWithValue(bell),
          handsFreeBackgroundProvider.overrideWithValue(background),
          malaSoundPlayerProvider.overrideWithValue(click),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder:
              (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(textScale)),
                child: child!,
              ),
          home: const RefugeScreen(imageAsset: 'missing.jpg'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byIcon(AppAssets.headphones));
    await tester.tap(find.byIcon(AppAssets.headphones));
    await tester.pumpAndSettle();
  }

  testWidgets('a bell starts each round, and it counts when its time is over', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, button('Start'));
    expect(find.text('Get ready'), findsOneWidget);
    expect((bell.rung, background.isOn), (0, true));
    await wait(tester, 11);
    expect(find.text('Recite'), findsOneWidget);
    expect((bell.rung, stored().today), (1, 27));
    expect(click.clicks, 0);
    await wait(tester, 20);
    expect(find.text('Prostrate'), findsOneWidget);
    expect((bell.rung, click.clicks, stored().today), (1, 1, 27));
    await wait(tester, 8);
    expect(stored().today, 27);
    await wait(tester, 2);
    expect(find.text('Recite'), findsOneWidget);
    expect((bell.rung, stored().today, stored().total), (2, 28, 1228));

    // Left in the middle, the round doesn't count.
    await wait(tester, 20);
    await tap(tester, find.byTooltip('Leave'));
    expect(background.isOn, isFalse);
    await wait(tester, 60);
    expect((bell.rung, stored().today), (2, 28));
    expect(find.text('Tap after each round'), findsOneWidget);
  });

  testWidgets('it stops after the last round, with three bells', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('21'));
    expect(find.text('21 rounds take about 11 minutes'), findsOneWidget);
    await tap(tester, button('Start'));
    await tap(tester, button('Start now'));
    await wait(tester, 21 * 30 - 1);
    expect((bell.rung, stored().today), (21, 47));
    await wait(tester, 2);
    expect(find.text('rounds done'), findsOneWidget);
    expect(background.isOn, isTrue);
    await wait(tester, 20);
    expect((bell.rung, stored().today), (24, 48));
    expect(background.isOn, isFalse);

    await tap(tester, button('21 more'));
    expect(find.text('Get ready'), findsOneWidget);
    await tap(tester, button('Start now'));
    await wait(tester, 21 * 30 + 1);
    await tap(tester, button('Dedicate'));
    await tester.pumpAndSettle();
    expect(stored().today, 69);
    expect(find.text('Dedicate your practice'), findsOneWidget);
  });

  testWidgets('paused, the rounds and the time can be put right', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, button('Start'));
    await tap(tester, button('Start now'));
    await wait(tester, 75);
    expect(stored().today, 29);
    await tap(tester, button('Pause'));
    expect(background.isOn, isFalse);
    await wait(tester, 100);
    expect(stored().today, 29);

    await tap(tester, find.byTooltip('One round less'));
    await tap(tester, find.byTooltip('One round less'));
    // Never those from before.
    await tap(tester, find.byTooltip('One round less'));
    expect((stored().today, stored().total), (27, 1227));
    await tap(tester, find.byTooltip('One round more'));
    expect(stored().today, 28);
    // 15 of the 20 seconds for reciting had passed.
    await tap(tester, find.byTooltip('Recite: more time'));
    await tap(tester, find.byTooltip('Prostrate: more time'));
    expect(find.text('25 s'), findsOneWidget);
    expect(find.text('15 s'), findsOneWidget);
    await tap(tester, button('Resume'));
    await wait(tester, 9);
    expect(find.text('Recite'), findsOneWidget);
    await wait(tester, 2);
    expect(find.text('Prostrate'), findsOneWidget);
    await wait(tester, 13);
    expect(stored().today, 28);
    await wait(tester, 2);
    expect(stored().today, 29);
  });

  testWidgets('the pause button of the notification pauses it', (tester) async {
    await open(tester);
    await tap(tester, button('Start'));
    await tap(tester, button('Start now'));
    await wait(tester, 5);
    background.stopFromOutside!();
    await tester.pump();
    expect(find.text('Paused'), findsOneWidget);
    expect(button('Resume'), findsOneWidget);
  });

  testWidgets('what is chosen is kept; chanting waits for its recording', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.byTooltip('Prostrate: more time'));
    await tap(tester, find.text('I stop it'));
    expect(find.text('One round takes 35 seconds'), findsOneWidget);
    await tester.tap(find.text('Chanting'), warnIfMissed: false);
    await open(tester);
    expect(find.text('20 s'), findsOneWidget);
    expect(find.text('15 s'), findsOneWidget);
    expect(find.text('One round takes 35 seconds'), findsOneWidget);
    final chanting = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Chanting'),
    );
    expect(chanting.onPressed, isNull);

    await tap(tester, button('Start'));
    await tap(tester, button('Start now'));
    await wait(tester, 35 * 30);
    expect(stored().today, 57);
    expect(button('Pause'), findsOneWidget);
    await tap(tester, find.byTooltip('Leave'));
  });

  test('settings that make no sense fall back', () {
    expect(HandsFreeSettings.decode('{'), const HandsFreeSettings());
    expect(
      HandsFreeSettings.decode('{"recite":1,"act":500,"target":5}'),
      const HandsFreeSettings(recite: 5, act: 120),
    );
    const settings = HandsFreeSettings(recite: 45, act: 15, target: 0);
    expect(HandsFreeSettings.decode(settings.encode()), settings);
  });

  testWidgets('fits a phone, and the circle never moves', (tester) async {
    await tester.runAsync(() async {
      final font = File('assets/fonts/WBTibetanUchen.ttf').readAsBytes();
      for (final family in [
        'WBTibetanUchen',
        AppFontConfig.getFontFamily('en', FontType.content),
      ]) {
        await (FontLoader(family)
          ..addFont(font.then(ByteData.sublistView))).load();
      }
    });
    tester.view.padding = const FakeViewPadding(top: 34, bottom: 47);
    await open(tester);
    await tap(tester, find.text('21'));
    await tap(tester, button('Start'));
    final circle = find.byWidgetPredicate(
      (widget) =>
          widget is CustomPaint && widget.painter is HandsFreeRingPainter,
    );
    final place = tester.getRect(circle);
    expect(place.height, greaterThanOrEqualTo(220));
    void check(String text) {
      expect(find.text(text), findsOneWidget);
      expect(
        tester.getRect(circle),
        rectMoreOrLessEquals(place, epsilon: 0.1),
        reason: text,
      );
      expect(
        tester
            .state<ScrollableState>(find.byType(Scrollable).last)
            .position
            .maxScrollExtent,
        0,
      );
    }

    await tap(tester, button('Start now'));
    check('Recite');
    await tap(tester, find.byTooltip('Language'));
    await wait(tester, 1);
    await tap(tester, find.text('English'));
    await wait(tester, 1);
    check(refugePrayerMeaning);
    await tap(tester, button('Pause'));
    check('Paused');
    await tap(tester, button('Resume'));
    await wait(tester, 21 * 30);
    check('Rest for a moment');
    await wait(tester, 10);
  });

  for (final (size, scale, locale) in [
    (const Size(320, 568), 1.0, 'en'),
    (const Size(360, 780), 2.0, 'en'),
    (const Size(360, 780), 1.0, 'bo'),
  ]) {
    // An overflow fails the test by itself.
    testWidgets('opens at $size, text $scale times, in $locale', (
      tester,
    ) async {
      await open(tester, size: size, textScale: scale, locale: Locale(locale));
      await tap(tester, find.byType(FourThoughtsButton));
      await tap(tester, find.byType(FourThoughtsButton));
      await wait(tester, 3);
      await tap(tester, find.byType(FourThoughtsButton));
      expect(find.byType(FourThoughtsButton), findsNWidgets(2));
    });
  }
}
