import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pecha/core/l10n/generated/app_localizations.dart';
import 'package:flutter_pecha/core/storage/preferences_service.dart';
import 'package:flutter_pecha/core/storage/storage_keys.dart';
import 'package:flutter_pecha/core/theme/font_config.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/practice_entry.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_forms.dart';
import 'package:flutter_pecha/features/vajrasattva/domain/vajrasattva_text.dart';
import 'package:flutter_pecha/features/vajrasattva/presentation/screens/vajrasattva_screen.dart';
import 'package:flutter_pecha/features/vajrasattva/presentation/widgets/vajrasattva_counting.dart';
import 'package:flutter_pecha/features/vajrasattva/presentation/widgets/vajrasattva_moon.dart';
import 'package:flutter_pecha/features/vajrasattva/presentation/widgets/vajrasattva_recitation.dart';
import 'package:flutter_pecha/features/vajrasattva/presentation/widgets/vajrasattva_section.dart';
import 'package:flutter_pecha/shared/utils/helper_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../four_thoughts/four_thoughts_harness.dart'
    show FakeBell, chooseLanguage;

void main() {
  late FakeBell bell;
  final now = DateTime(2026, 12, 28, 9);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesService.instance.clear();
    bell = FakeBell();
  });

  Future<void> store({int total = 324, int today = 0}) =>
      SharedPreferencesService.instance.set(
        StorageKeys.vajrasattvaCount,
        PracticeCount(goal: 100000, total: total).at(now).add(today).encode(),
      );

  PracticeCount stored() => PracticeCount.decode(
    SharedPreferencesService.instance.getSync<String>(
      StorageKeys.vajrasattvaCount,
    ),
  );

  Future<void> pump(
    WidgetTester tester, {
    double textScale = 1,
    Size size = const Size(360, 780),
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
                body: SingleChildScrollView(child: VajrasattvaSection()),
              ),
        ),
        GoRoute(
          path: '/vajrasattva',
          name: 'home-vajrasattva',
          builder:
              (_, state) => VajrasattvaScreen(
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
  final counter = find.text('Tap after each mantra');

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openCounting(WidgetTester tester) async {
    await tap(tester, button('Continue'));
    await tap(tester, button('Begin the mantra'));
  }

  test('the text can be drawn: no letter that fonts leave apart', () {
    for (final text in [
      ...vajrasattvaVisualisation,
      vajrasattvaMantra,
      ...vajrasattvaConfession,
      vajrasattvaConfessionPrayer,
      vajrasattvaAnswer,
      vajrasattvaShortMantra,
      vajrasattvaSeed,
      ...vajrasattvaDedication,
    ]) {
      expect(text.contains('\u0FB0'), isFalse, reason: text);
    }
  });

  testWidgets('the first time, from the questions to the dedication', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Not started yet'), findsOneWidget);
    await tap(tester, button('Begin'));
    expect(find.byType(PracticeSetup), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '200');
    await tap(tester, button('Begin'));

    expect(find.byType(VajrasattvaVisualisation), findsOneWidget);
    await tap(tester, button('Begin the mantra'));
    await tap(tester, counter);
    await tap(tester, counter);
    expect(find.text('today, 202 / 100,000 in all'), findsOneWidget);

    await tap(tester, button('Finish'));
    expect(find.byType(VajrasattvaConfession), findsOneWidget);
    await tap(tester, button('Continue'));
    expect(find.byType(VajrasattvaPurified), findsOneWidget);
    expect(
      find.text(withTibetanLineBreakOpportunities(vajrasattvaShortMantra)),
      findsOneWidget,
    );
    await tap(tester, button('Continue'));
    expect(find.byType(VajrasattvaEnding), findsOneWidget);
    expect(find.text('99,798 to go'), findsOneWidget);
    await tap(tester, button('Finish'));

    expect(find.byType(VajrasattvaScreen), findsNothing);
    expect(find.text('202 / 100,000'), findsOneWidget);
    expect(find.text('2 today'), findsOneWidget);
  });

  testWidgets('its count is its own, not refuge\'s', (tester) async {
    await SharedPreferencesService.instance.set(
      StorageKeys.refugeCount,
      const PracticeCount(goal: 100000, total: 5000).encode(),
    );
    await store();
    await pump(tester);
    expect(find.text('324 / 100,000'), findsOneWidget);
    await openCounting(tester);
    await tap(tester, counter);
    expect(stored().total, 325);
    expect(
      PracticeCount.decode(
        SharedPreferencesService.instance.getSync<String>(
          StorageKeys.refugeCount,
        ),
      ).total,
      5000,
    );
  });

  testWidgets('undo, and a bell on the 108th', (tester) async {
    await store(today: 107);
    await pump(tester);
    await openCounting(tester);
    await tap(tester, counter);
    expect(bell.rung, 1);
    expect(find.text('1 mala done'), findsOneWidget);
    await tap(tester, find.text('Undo'));
    expect(stored().today, 107);
  });

  testWidgets('counts over the large text too, in the script chosen', (
    tester,
  ) async {
    await store();
    await pump(tester);
    await openCounting(tester);
    await chooseLanguage(tester, 'English');
    await tap(tester, find.text('Larger text'));
    expect(find.text(vajrasattvaMantraPronunciation), findsOneWidget);
    await tester.tapAt(const Offset(180, 200));
    await tap(tester, find.text('Tap anywhere to count'));
    expect(stored().today, 2);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(counter, findsOneWidget);
    expect(find.text(vajrasattvaMantraPronunciation), findsOneWidget);
  });

  testWidgets('back goes one page back, and closes from counting', (
    tester,
  ) async {
    await store(today: 3);
    await pump(tester);
    await openCounting(tester);
    await tap(tester, button('Finish'));
    await tap(tester, button('Continue'));
    Future<void> back() async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    await back();
    expect(find.byType(VajrasattvaConfession), findsOneWidget);
    await back();
    expect(find.byType(VajrasattvaCounting), findsOneWidget);
    await back();
    expect(find.byType(VajrasattvaScreen), findsNothing);
  });

  testWidgets('the arrows go back a page too', (tester) async {
    await store(today: 3);
    await pump(tester);
    await openCounting(tester);
    await tap(tester, button('Finish'));
    await tap(tester, button('Continue'));
    await tap(tester, find.byTooltip('Back'));
    expect(find.byType(VajrasattvaConfession), findsOneWidget);
    await tap(tester, find.byTooltip('Back'));
    expect(find.byType(VajrasattvaCounting), findsOneWidget);
  });

  testWidgets('English, once chosen, stays on the next pages', (tester) async {
    await store(today: 3);
    await pump(tester);
    await tap(tester, button('Continue'));
    await chooseLanguage(tester, 'English');
    expect(find.text(vajrasattvaVisualisationMeaning), findsOneWidget);
    await tap(tester, button('Begin the mantra'));
    await tap(tester, button('Finish'));
    await tap(tester, button('Continue'));
    expect(find.text(vajrasattvaAnswerMeaning), findsOneWidget);
    await tap(tester, button('Continue'));
    expect(find.text(vajrasattvaDedicationMeaning), findsOneWidget);
    // And the next time the app opens.
    await pump(tester);
    await tap(tester, button('Continue'));
    expect(find.text(vajrasattvaVisualisationMeaning), findsOneWidget);
  });

  testWidgets('adds by hand from Home', (tester) async {
    await store();
    await pump(tester);
    await tap(tester, find.text('Add manually'));
    expect(
      find.text('For mantras counted on a mala, 108 a round.'),
      findsOneWidget,
    );
    await tap(tester, find.text('+108'));
    await tap(tester, button('Add 108'));
    expect(find.byType(VajrasattvaScreen), findsNothing);
    expect(find.text('432 / 100,000'), findsOneWidget);
    await tap(tester, find.text('Undo'));
    expect(stored().total, 324);
  });

  testWidgets('finishing without a mantra today just closes', (tester) async {
    await store();
    await pump(tester);
    await openCounting(tester);
    await tap(tester, button('Finish'));
    expect(find.byType(VajrasattvaScreen), findsNothing);
  });

  testWidgets('nothing scrolls on the phone, or moves with the language', (
    tester,
  ) async {
    // The stand-in font of tests is far wider than a real one.
    await tester.runAsync(() async {
      final font = File('assets/fonts/WBTibetanUchen.ttf').readAsBytes();
      for (final family in [
        'WBTibetanUchen',
        AppFontConfig.getFontFamily('en', FontType.content),
        'Roboto',
      ]) {
        await (FontLoader(family)
          ..addFont(font.then(ByteData.sublistView))).load();
      }
    });
    tester.view.padding = const FakeViewPadding(top: 34, bottom: 47);
    void expectFits(String page) => expect(
      tester
          .state<ScrollableState>(find.byType(Scrollable).last)
          .position
          .maxScrollExtent,
      0,
      reason: page,
    );
    for (final size in [const Size(360, 820), const Size(390, 844)]) {
      await store(today: 3);
      await pump(tester, size: size);
      await tap(tester, button('Continue'));
      expectFits('visualisation');
      final moon = tester.getRect(find.byType(VajrasattvaMoon));
      await chooseLanguage(tester, 'English');
      expect(tester.getRect(find.byType(VajrasattvaMoon)), moon);
      await tap(tester, button('Begin the mantra'));
      expectFits('counting');
      final places = [find.byType(VajrasattvaMoon), counter];
      await chooseLanguage(tester, 'Tibetan');
      final before = places.map(tester.getRect).toList();
      await chooseLanguage(tester, 'English');
      expect(places.map(tester.getRect).toList(), before);
      await tap(tester, button('Finish'));
      expectFits('confession');
      await tap(tester, button('Continue'));
      expectFits('purified');
      await tap(tester, button('Continue'));
      expectFits('ending');
    }
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(360, 780), 2.0),
  ]) {
    testWidgets('every page works at $size, text $scale times', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, size: size, textScale: scale);
      await tap(tester, button('Begin'));
      await tap(tester, button('Begin'));
      await tap(tester, button('Begin the mantra'));
      await tap(tester, counter);
      expect(
        find.bySemanticsLabel('Count one mantra. 1 today'),
        findsOneWidget,
      );
      await tap(tester, find.text('Larger text'));
      await tap(tester, find.byTooltip('Close'));
      await tap(tester, button('Finish'));
      await tap(tester, button('Continue'));
      await tap(tester, button('Continue'));
      await tap(tester, button('Finish'));
      expect(find.text('1 today'), findsOneWidget);
      semantics.dispose();
    });
  }

  testWidgets('opens in Tibetan too', (tester) async {
    await store(today: 27);
    await pump(tester, locale: const Locale('bo'));
    expect(tester.takeException(), isNull);
  });
}
