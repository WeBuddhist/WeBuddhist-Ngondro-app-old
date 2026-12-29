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
import 'package:flutter_pecha/features/refuge/domain/refuge_prayer.dart';
import 'package:flutter_pecha/features/refuge/presentation/screens/refuge_screen.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_counting.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_ending.dart';
import 'package:flutter_pecha/features/practice_count/presentation/practice_entry.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_forms.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_section.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../four_thoughts/four_thoughts_harness.dart'
    show FakeBell, chooseLanguage;

void main() {
  late FakeBell bell;
  late DateTime now;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesService.instance.clear();
    bell = FakeBell();
    now = DateTime(2026, 12, 28, 9);
  });

  Future<void> store({int total = 1200, int today = 0}) =>
      SharedPreferencesService.instance.set(
        StorageKeys.refugeCount,
        PracticeCount(goal: 100000, total: total).at(now).add(today).encode(),
      );

  PracticeCount stored() => PracticeCount.decode(
    SharedPreferencesService.instance.getSync<String>(StorageKeys.refugeCount),
  );

  Future<void> pump(
    WidgetTester tester, {
    double textScale = 1,
    Size size = const Size(360, 780),
    Locale locale = const Locale('en'),
    String imageAsset = 'missing.jpg',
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
                body: SingleChildScrollView(child: RefugeSection()),
              ),
        ),
        GoRoute(
          path: '/refuge',
          name: 'home-refuge',
          builder:
              (_, state) => RefugeScreen(
                entry: PracticeEntry.of(state.uri.queryParameters),
                imageAsset: imageAsset,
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
  final counter = find.text('Tap after each round');

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('PracticeCount', () {
    final start = PracticeCount(
      goal: 100000,
      total: 1200,
    ).at(DateTime(2026, 12, 28));

    test('a new day starts at 0 and keeps the total', () {
      final next = start.add(27).at(DateTime(2026, 12, 29));
      expect((next.today, next.total, next.goal), (0, 1227, 100000));
      expect(next.additions, isEmpty);
      expect(next.undo(), next);
    });

    test('takes back the latest additions, one at a time', () {
      final count = start.add(1).add(108).undo();
      expect((count.today, count.total), (1, 1201));
      expect(count.undo(), start);
    });

    test('keeps only the latest additions, and every round', () {
      var count = start;
      for (var i = 0; i < 200; i++) {
        count = count.add(1);
      }
      expect(count.additions, hasLength(50));
      expect((count.today, count.total), (200, 1400));
    });

    test('the ring is full on every 108th round, and starts again', () {
      expect(start.malaProgress, 0);
      expect(start.isMalaFull, isFalse);
      expect(start.add(54).malaProgress, 0.5);
      final full = start.add(216);
      expect((full.isMalaFull, full.malaProgress, full.malas), (true, 1, 2));
      expect(full.add(1).malaProgress, 1 / 108);
    });

    test('progress stops at the goal', () {
      final count = start.add(200000);
      expect((count.progress, count.left), (1, 0));
      expect(const PracticeCount().progress, 0);
    });

    test('comes back as it was stored, and starts anew from nonsense', () {
      final count = start.add(27);
      expect(PracticeCount.decode(count.encode()), count);
      for (final broken in [null, '', '{}', '[]', '{"goal":"3"}']) {
        expect(PracticeCount.decode(broken), const PracticeCount());
      }
    });
  });

  test('numbers get their commas while they are typed', () {
    TextEditingValue type(String before, String text, int cursor) =>
        const PracticeNumberFormatter().formatEditUpdate(
          TextEditingValue(text: before),
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: cursor),
          ),
        );
    expect(type('300', '3000', 4).text, '3,000');
    expect(type('3,000', '3,00', 4).text, '300');
    expect(type('', 'a', 1).text, '');
    // Too long: stays as it was.
    expect(type('1,234,567', '1,234,5678', 10).text, '1,234,567');
    // A 9 typed after the 1 keeps the cursor after the 9.
    final middle = type('1,000', '19,000', 2);
    expect(middle.text, '19,000');
    expect(middle.selection.end, 2);
  });

  testWidgets('the first time, it asks where to begin', (tester) async {
    await pump(tester);
    expect(find.text('Not started yet'), findsOneWidget);
    expect(find.text('Add manually'), findsNothing);
    await tap(tester, button('Begin'));

    expect(find.byType(PracticeSetup), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '30000');
    expect(find.text('30,000'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '111111');
    await tap(tester, button('Start counting'));
    expect(find.text('today, 30,000 / 111,111 in all'), findsOneWidget);
    expect((stored().total, stored().goal), (30000, 111111));
  });

  testWidgets('an empty goal is the usual one', (tester) async {
    await pump(tester);
    await tap(tester, button('Begin'));
    await tester.enterText(find.byType(TextField).last, '');
    await tap(tester, button('Start counting'));
    expect((stored().total, stored().goal), (0, 100000));
  });

  testWidgets('leaving before starting keeps it not started', (tester) async {
    await pump(tester);
    await tap(tester, button('Begin'));
    await tap(tester, find.byTooltip('Back'));
    expect(find.text('Not started yet'), findsOneWidget);
    expect(stored().isStarted, isFalse);
  });

  testWidgets('counts taps, takes them back and keeps them', (tester) async {
    await store();
    await pump(tester);
    expect(find.text('1,200 / 100,000'), findsOneWidget);
    expect(find.text('None yet today'), findsOneWidget);
    await tap(tester, button('Continue'));

    await tap(tester, counter);
    // Two quick taps count twice.
    await tester.tap(counter);
    await tester.tap(counter);
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);
    expect(find.text('today, 1,203 / 100,000 in all'), findsOneWidget);

    await tap(tester, find.text('Undo'));
    expect(find.text('2'), findsOneWidget);
    expect((stored().today, stored().total), (2, 1202));

    await tap(tester, find.byTooltip('Leave'));
    expect(find.text('1,202 / 100,000'), findsOneWidget);
    expect(find.text('2 today'), findsOneWidget);

    // Opened again another day.
    now = DateTime(2026, 12, 29, 0, 1);
    await pump(tester);
    expect(find.text('1,202 / 100,000'), findsOneWidget);
    expect(find.text('None yet today'), findsOneWidget);
  });

  testWidgets('a round after midnight belongs to the new day', (tester) async {
    await store(today: 27);
    now = DateTime(2026, 12, 28, 23, 59);
    await pump(tester);
    await tap(tester, button('Continue'));
    now = DateTime(2026, 12, 29);
    await tap(tester, counter);
    expect((stored().today, stored().total), (1, 1228));
  });

  testWidgets('a bell sounds on the 108th round only', (tester) async {
    await store(today: 106);
    await pump(tester);
    await tap(tester, button('Continue'));
    await tap(tester, counter);
    expect(bell.rung, 0);
    await tap(tester, counter);
    expect(bell.rung, 1);
    expect(find.text('1 mala done'), findsOneWidget);
    await tap(tester, find.text('1 mala done'));
    expect(bell.rung, 1);
    expect(counter, findsOneWidget);
  });

  testWidgets('the whole image counts too, and back closes it first', (
    tester,
  ) async {
    await store();
    await pump(tester);
    await tap(tester, button('Continue'));
    await tap(tester, find.byTooltip('Show thangka'));
    expect(find.text('Tap anywhere to count'), findsOneWidget);
    await tester.tapAt(const Offset(180, 300));
    await tap(tester, find.text('Tap anywhere to count'));
    expect(stored().today, 2);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(RefugeCounting), findsOneWidget);
    expect(counter, findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(RefugeScreen), findsNothing);
  });

  testWidgets('adds by hand from Home, and undo takes it back', (tester) async {
    await store();
    await pump(tester);
    await tap(tester, find.text('Add manually'));
    expect(find.byType(PracticeAddByHand), findsOneWidget);
    // Nothing to add yet.
    await tap(tester, button('Enter a number'));
    expect(find.byType(PracticeAddByHand), findsOneWidget);

    await tap(tester, find.text('+108'));
    await tap(tester, find.text('+1,000'));
    expect(find.text('New total: 2,308 / 100,000'), findsOneWidget);
    await tap(tester, button('Add 1,108'));
    expect(find.byType(RefugeScreen), findsNothing);
    expect(find.text('2,308 / 100,000'), findsOneWidget);
    expect(find.text('1,108 added'), findsOneWidget);

    await tap(tester, find.text('Undo'));
    expect(find.text('1,200 / 100,000'), findsOneWidget);
    expect(stored().total, 1200);
  });

  testWidgets('numbers entered by mistake can be put right', (tester) async {
    await store(today: 1027);
    await pump(tester);
    await tap(tester, find.text('Edit'));
    expect(find.byType(PracticeEdit), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '27');
    // The total goes down with today's number.
    expect(find.text('1,227'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '111111');
    await tap(tester, button('Save'));
    expect(find.byType(RefugeScreen), findsNothing);
    expect(find.text('1,227 / 111,111'), findsOneWidget);
    expect(find.text('27 today'), findsOneWidget);
    expect((stored().today, stored().total), (27, 1227));

    await tap(tester, find.text('Edit'));
    await tester.enterText(find.byType(TextField).at(1), '20');
    await tester.enterText(find.byType(TextField).last, '');
    await tap(tester, button('Save'));
    expect((stored().today, stored().total, stored().goal), (20, 20, 111111));

    // Going back changes nothing.
    await tap(tester, find.text('Edit'));
    await tester.enterText(find.byType(TextField).first, '5');
    await tap(tester, find.byTooltip('Back'));
    expect(stored().today, 20);
  });

  testWidgets('adds by hand while counting, and goes back to it', (
    tester,
  ) async {
    await store(today: 5);
    await pump(tester);
    await tap(tester, button('Continue'));
    await tap(tester, button('Add manually'));
    await tester.enterText(find.byType(TextField), '21');
    await tester.pump();
    await tap(tester, button('Add 21'));
    expect(find.text('26'), findsOneWidget);
    // Counting on puts the message away, with its Undo.
    await tap(tester, counter);
    expect(find.text('21 added'), findsNothing);
    expect(stored().today, 27);
  });

  testWidgets('finishing shows the dedication and the numbers', (tester) async {
    await store(today: 27);
    await pump(tester);
    await tap(tester, button('Continue'));
    await tap(tester, button('Finish'));
    expect(find.byType(RefugeEnding), findsOneWidget);
    expect(find.text('27'), findsOneWidget);
    expect(find.text('1,227 / 100,000'), findsOneWidget);
    expect(find.text('98,773 to go'), findsOneWidget);
    await tap(tester, find.text('Keep counting'));
    expect(counter, findsOneWidget);
    await tap(tester, button('Finish'));
    await tap(tester, button('Finish'));
    expect(find.byType(RefugeScreen), findsNothing);
  });

  testWidgets('finishing without a round today just closes', (tester) async {
    await store();
    await pump(tester);
    await tap(tester, button('Continue'));
    await tap(tester, button('Finish'));
    expect(find.byType(RefugeScreen), findsNothing);
  });

  testWidgets('counting fits the phone, and nothing moves with the language', (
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
    for (final size in [const Size(360, 820), const Size(390, 844)]) {
      await store();
      await pump(tester, size: size);
      await tap(tester, button('Continue'));
      expect(
        tester
            .state<ScrollableState>(find.byType(Scrollable).last)
            .position
            .maxScrollExtent,
        0,
      );
      final places = [find.byTooltip('Show thangka'), counter];
      final before = places.map(tester.getRect).toList();
      await chooseLanguage(tester, 'English');
      expect(find.text(refugePrayerMeaning), findsOneWidget);
      expect(places.map(tester.getRect).toList(), before);
    }
  });

  for (final (size, scale) in [
    (const Size(360, 780), 1.0),
    (const Size(320, 568), 1.0),
    (const Size(360, 780), 2.0),
  ]) {
    testWidgets('every page works at $size, text $scale times', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, size: size, textScale: scale);
      await tap(tester, button('Begin'));
      await tester.enterText(find.byType(TextField).first, '9999990');
      await tap(tester, button('Start counting'));
      await tap(tester, counter);
      expect(find.bySemanticsLabel('Count one round. 1 today'), findsOneWidget);
      await tap(tester, find.byTooltip('Show thangka'));
      await tap(tester, find.byTooltip('Close'));
      await tap(tester, button('Add manually'));
      await tap(tester, find.byTooltip('Back'));
      await tap(tester, button('Finish'));
      expect(find.text('Complete'), findsOneWidget);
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

  testWidgets('a round is felt', (tester) async {
    final felt = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') felt.add(call.arguments);
        return null;
      },
    );
    await store();
    await pump(tester);
    await tap(tester, button('Continue'));
    felt.clear();
    await tap(tester, counter);
    expect(felt, ['HapticFeedbackType.lightImpact']);
  });
}
