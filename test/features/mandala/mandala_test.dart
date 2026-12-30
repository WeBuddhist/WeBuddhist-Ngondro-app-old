import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pecha/core/l10n/generated/app_localizations.dart';
import 'package:flutter_pecha/core/storage/preferences_service.dart';
import 'package:flutter_pecha/core/storage/storage_keys.dart';
import 'package:flutter_pecha/core/theme/font_config.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/mala/presentation/providers/mala_providers.dart';
import 'package:flutter_pecha/features/mala/presentation/services/mala_sound_player.dart';
import 'package:flutter_pecha/features/mandala/domain/mandala_text.dart';
import 'package:flutter_pecha/features/mandala/presentation/screens/mandala_screen.dart';
import 'package:flutter_pecha/features/mandala/presentation/widgets/mandala_plate.dart';
import 'package:flutter_pecha/features/mandala/presentation/widgets/mandala_section.dart';
import 'package:flutter_pecha/features/practice_count/domain/hands_free_settings.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/hands_free/hands_free_background.dart';
import 'package:flutter_pecha/features/practice_count/presentation/practice_entry.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_ending.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../four_thoughts/four_thoughts_harness.dart'
    show FakeBell, chooseLanguage;

class _FakeClick extends MalaSoundPlayer {
  int clicks = 0;

  @override
  void play() => clicks++;
}

class _NoBackground implements HandsFreeBackground {
  @override
  void start({required String title, required VoidCallback onStopped}) {}

  @override
  void stop() {}

  @override
  void dispose() {}
}

void main() {
  late FakeBell bell;
  late _FakeClick click;
  final now = DateTime(2026, 12, 29, 9);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesService.instance.clear();
    bell = FakeBell();
    click = _FakeClick();
  });

  Future<void> store({int total = 540, int today = 36}) =>
      SharedPreferencesService.instance.set(
        StorageKeys.mandalaCount,
        PracticeCount(goal: 100000, total: total).at(now).add(today).encode(),
      );

  PracticeCount stored() => PracticeCount.decode(
    SharedPreferencesService.instance.getSync<String>(StorageKeys.mandalaCount),
  );

  Future<void> pump(
    WidgetTester tester, {
    double textScale = 1,
    Size size = const Size(360, 820),
    Locale locale = const Locale('en'),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder:
              (_, __) => const Scaffold(
                body: SingleChildScrollView(child: MandalaSection()),
              ),
        ),
        GoRoute(
          path: '/mandala',
          name: 'home-mandala',
          builder:
              (_, state) => MandalaScreen(
                entry: PracticeEntry.of(state.uri.queryParameters),
              ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          fourThoughtsClockProvider.overrideWithValue(() => now),
          fourThoughtsBellProvider.overrideWithValue(bell),
          malaSoundPlayerProvider.overrideWithValue(click),
          handsFreeBackgroundProvider.overrideWithValue(_NoBackground()),
        ],
        child: MaterialApp.router(
          routerConfig: router,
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
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder button(String label) => find.widgetWithText(FourThoughtsButton, label);
  final counter = find.text('Tap after each offering');

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  // Hands-free keeps drawing, so nothing ever settles.
  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
  }

  Future<void> wait(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  Future<void> openCounting(WidgetTester tester) async {
    await tap(tester, button('Continue'));
    await tap(tester, button('Begin offering'));
  }

  Future<void> openHandsFree(WidgetTester tester) async {
    await openCounting(tester);
    await tap(tester, find.text('Hands-free'));
  }

  double scrollExtent(WidgetTester tester) =>
      tester
          .state<ScrollableState>(find.byType(Scrollable).last)
          .position
          .maxScrollExtent;

  test('the text can be drawn: no letter that fonts leave apart', () {
    for (final text in [...mandalaVerse, mandalaMantra]) {
      expect(text.contains('\u0FB0'), isFalse, reason: text);
      expect(text.contains('་་'), isFalse, reason: text);
    }
  });

  test('the heaps appear in turn, and are wiped off together', () {
    List<double> shown(double progress) => [
      for (var i = 0; i < 7; i++) mandalaHeapShown(i, progress, 0.8),
    ];
    expect(shown(0), everyElement(0));
    final halfway = shown(0.4);
    expect(halfway.first, 1);
    expect(halfway.last, 0);
    expect(shown(0.799), everyElement(greaterThan(0.5)));
    expect(shown(0.8), everyElement(1));
    final clearing = shown(0.9);
    expect(clearing.toSet(), hasLength(1));
    expect(clearing.first, inExclusiveRange(0, 1));
    expect(shown(0.99), everyElement(0));
  });

  testWidgets('from the first time to the dedication', (tester) async {
    await pump(tester);
    expect(find.text('Not started yet'), findsOneWidget);
    await tap(tester, button('Begin'));
    await tester.enterText(find.byType(TextField).first, '500');
    await tap(tester, button('Start'));
    expect(find.textContaining('1 Mount Meru'), findsOneWidget);
    await tap(tester, button('Begin offering'));
    await tap(tester, counter);
    await tap(tester, counter);
    expect((stored().today, stored().total), (2, 502));
    await tap(tester, find.text('Undo'));
    expect(stored().today, 1);

    await tap(tester, button('Add manually'));
    await tap(tester, find.text('+108'));
    await tap(tester, button('Add 108'));
    expect(stored().total, 609);
    await tap(tester, button('Finish'));
    expect(find.byType(PracticeDedication), findsOneWidget);
    await tap(tester, button('Finish'));
    expect(find.text('609 / 100,000'), findsOneWidget);
    expect(find.text('109 today'), findsOneWidget);
  });

  testWidgets('Home opens adding and correcting, and they go back there', (
    tester,
  ) async {
    await store();
    await pump(tester);
    await tap(tester, find.text('Edit'));
    await tester.enterText(find.byType(TextField).first, '30');
    await tap(tester, button('Save'));
    expect(find.text('30 today'), findsOneWidget);
    expect(find.text('570 / 100,000'), findsOneWidget);
    await tap(tester, find.text('Add manually'));
    await tap(tester, find.text('+21'));
    await tap(tester, button('Add 21'));
    expect(find.text('591 / 100,000'), findsOneWidget);
  });

  testWidgets('hands-free: offer, clear the plate, and it counts', (
    tester,
  ) async {
    // Refuge's times are its own.
    await SharedPreferencesService.instance.set(
      StorageKeys.refugeHandsFree,
      const HandsFreeSettings(recite: 60, act: 60).encode(),
    );
    await store();
    await pump(tester);
    await openHandsFree(tester);
    expect(find.text('25 s'), findsOneWidget);
    expect(find.text('5 s'), findsOneWidget);
    expect(find.text('21 rounds take about 11 minutes'), findsOneWidget);
    await press(tester, button('Start'));
    await press(tester, button('Start now'));
    await wait(tester, 24);
    expect(find.text('Offer'), findsOneWidget);
    expect(find.textContaining('Clear the plate in'), findsOneWidget);
    expect((bell.rung, click.clicks, stored().today), (1, 0, 36));
    await wait(tester, 2);
    expect(find.text('Clear the plate'), findsOneWidget);
    expect((click.clicks, stored().today), (1, 36));
    await wait(tester, 5);
    expect(find.text('Offer'), findsOneWidget);
    expect((bell.rung, stored().today, stored().total), (2, 37, 577));
    expect(find.text('/ 21'), findsOneWidget);

    await press(tester, button('Pause'));
    await press(tester, find.byTooltip('Offer: less time'));
    await press(tester, find.byTooltip('Clear: more time'));
    await press(tester, find.byTooltip('One round more'));
    expect(stored().today, 38);
    await press(tester, button('Resume'));
    await wait(tester, 19 * 30 + 2);
    expect(find.text('rounds done'), findsOneWidget);
    expect(stored().today, 57);
    await wait(tester, 10);
    await press(tester, button('Dedicate'));
    await tester.pumpAndSettle();
    expect(find.byType(PracticeDedication), findsOneWidget);

    final settings = SharedPreferencesService.instance;
    expect(
      HandsFreeSettings.decode(
        settings.getSync<String>(StorageKeys.mandalaHandsFree),
      ),
      const HandsFreeSettings(recite: 20, act: 10, target: 21),
    );
    expect(
      HandsFreeSettings.decode(
        settings.getSync<String>(StorageKeys.refugeHandsFree),
      ),
      const HandsFreeSettings(recite: 60, act: 60),
    );
  });

  testWidgets('fits a phone in both languages, and the plate never moves', (
    tester,
  ) async {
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
    await store();
    await pump(tester);
    tester.view.padding = const FakeViewPadding(top: 34, bottom: 47);
    await tap(tester, button('Continue'));
    expect(scrollExtent(tester), 0);
    await chooseLanguage(tester, 'English');
    expect(find.text(mandalaVerseMeaning), findsOneWidget);
    await tap(tester, button('Begin offering'));
    expect(scrollExtent(tester), 0);
    await tap(tester, find.text('Hands-free'));
    await press(tester, button('Start'));
    final place = tester.getRect(find.byType(MandalaPlate));
    expect(place.height, greaterThanOrEqualTo(180));
    void check(String text) {
      expect(find.text(text), findsOneWidget);
      expect(
        tester.getRect(find.byType(MandalaPlate)),
        rectMoreOrLessEquals(place, epsilon: 0.1),
        reason: text,
      );
      expect(scrollExtent(tester), 0);
    }

    await press(tester, button('Start now'));
    check('Offer');
    await wait(tester, 26);
    check('Clear the plate');
    await press(tester, button('Pause'));
    check('Paused');
    await press(tester, button('Resume'));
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
      await store();
      await pump(tester, size: size, textScale: scale, locale: Locale(locale));
      await tap(tester, find.byType(FourThoughtsButton));
      await tap(tester, find.byType(FourThoughtsButton));
      final handsFree =
          AppLocalizations.of(
            tester.element(find.byType(MandalaScreen)),
          )!.hands_free;
      await tap(tester, find.text(handsFree));
      await press(tester, find.byType(FourThoughtsButton));
      await press(tester, find.byType(FourThoughtsButton));
      await wait(tester, 3);
      await press(tester, find.byType(FourThoughtsButton));
      expect(find.byType(FourThoughtsButton), findsNWidgets(2));
    });
  }
}
