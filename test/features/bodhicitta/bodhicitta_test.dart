import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/l10n/generated/app_localizations.dart';
import 'package:flutter_pecha/core/storage/preferences_service.dart';
import 'package:flutter_pecha/core/storage/storage_keys.dart';
import 'package:flutter_pecha/features/bodhicitta/domain/bodhicitta_text.dart';
import 'package:flutter_pecha/features/bodhicitta/presentation/screens/bodhicitta_screen.dart';
import 'package:flutter_pecha/features/bodhicitta/presentation/widgets/bodhicitta_section.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/mala/presentation/providers/mala_providers.dart';
import 'package:flutter_pecha/features/mala/presentation/services/mala_sound_player.dart';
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
        StorageKeys.bodhicittaCount,
        PracticeCount(goal: 100000, total: total).at(now).add(today).encode(),
      );

  PracticeCount stored() => PracticeCount.decode(
    SharedPreferencesService.instance.getSync<String>(
      StorageKeys.bodhicittaCount,
    ),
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
                body: SingleChildScrollView(child: BodhicittaSection()),
              ),
        ),
        GoRoute(
          path: '/bodhicitta',
          name: 'home-bodhicitta',
          builder:
              (_, state) => BodhicittaScreen(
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
  final counter = find.text('Tap after each verse');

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
    await tap(tester, button('Begin the verse'));
  }

  Future<void> openHandsFree(WidgetTester tester) async {
    await openCounting(tester);
    await tap(tester, find.text('Hands-free'));
  }

  test('the text can be drawn: no letter that fonts leave apart', () {
    for (final text in [
      ...bodhicittaImmeasurables,
      ...bodhicittaVerse,
      ...bodhicittaClosing,
    ]) {
      expect(text.contains('\u0FB0'), isFalse, reason: text);
      expect(text.contains('་་'), isFalse, reason: text);
    }
  });

  test('hands-free has nothing to do after a verse, also when read back', () {
    const usual = HandsFreeSettings.verses();
    expect(usual.copyWith(act: 10).act, 0);
    expect(
      HandsFreeSettings.decode(
        usual.copyWith(recite: 30, target: 21).encode(),
        usual: usual,
      ),
      const HandsFreeSettings.verses(recite: 30, target: 21),
    );
  });

  testWidgets('from the first time to the dedication', (tester) async {
    await pump(tester);
    expect(find.text('Not started yet'), findsOneWidget);
    await tap(tester, button('Begin'));
    await tester.enterText(find.byType(TextField).first, '500');
    await tap(tester, button('Start'));
    expect(find.text('The four immeasurables'), findsOneWidget);
    await tap(tester, button('Begin the verse'));
    await tap(tester, counter);
    await tap(tester, counter);
    expect((stored().today, stored().total), (2, 502));
    await tap(tester, find.text('Undo'));
    expect(stored().today, 1);

    await tap(tester, button('Finish'));
    await chooseLanguage(tester, 'English');
    expect(find.text(bodhicittaClosingMeaning), findsOneWidget);
    // Neither of the verses around it counts.
    expect(stored().today, 1);
    await tap(tester, button('Continue'));
    expect(find.byType(PracticeDedication), findsOneWidget);
    await tap(tester, button('Finish'));
    expect(find.text('501 / 100,000'), findsOneWidget);
  });

  testWidgets('finishing without a verse today just closes', (tester) async {
    await store(today: 0);
    await pump(tester);
    await openCounting(tester);
    await tap(tester, button('Finish'));
    expect(find.byType(BodhicittaSection), findsOneWidget);
  });

  testWidgets('Home opens adding and correcting, and they go back there', (
    tester,
  ) async {
    await store();
    await pump(tester);
    await tap(tester, find.text('Edit'));
    await tester.enterText(find.byType(TextField).first, '30');
    await tap(tester, button('Save'));
    expect(find.text('570 / 100,000'), findsOneWidget);
    await tap(tester, find.text('Add manually'));
    await tap(tester, find.text('+21'));
    await tap(tester, button('Add 21'));
    expect(find.text('591 / 100,000'), findsOneWidget);
  });

  testWidgets('hands-free: a bell for each verse, and it counts', (
    tester,
  ) async {
    await store();
    await pump(tester);
    await openHandsFree(tester);
    expect(find.text('20 s'), findsOneWidget);
    expect(find.text('108 rounds take about 36 minutes'), findsOneWidget);
    await tap(tester, find.text('21'));
    await press(tester, button('Start'));
    await press(tester, button('Start now'));
    await wait(tester, 5);
    expect(find.text('Recite'), findsOneWidget);
    expect(find.textContaining('Next round in'), findsOneWidget);
    expect((bell.rung, stored().today), (1, 36));
    await wait(tester, 16);
    expect((bell.rung, stored().today, stored().total), (2, 37, 577));
    await wait(tester, 20 * 20);
    expect(find.text('rounds done'), findsOneWidget);
    expect((stored().today, click.clicks), (57, 0));
    await wait(tester, 10);
    await press(tester, button('Dedicate'));
    await tester.pumpAndSettle();
    // The closing verse comes before the dedication.
    await tap(tester, button('Continue'));
    expect(find.byType(PracticeDedication), findsOneWidget);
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
            tester.element(find.byType(BodhicittaScreen)),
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
