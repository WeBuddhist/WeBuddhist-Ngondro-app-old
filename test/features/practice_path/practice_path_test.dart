import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/l10n/generated/app_localizations.dart';
import 'package:flutter_pecha/core/storage/preferences_service.dart';
import 'package:flutter_pecha/core/storage/storage_keys.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_path/domain/practice_path.dart';
import 'package:flutter_pecha/features/practice_path/presentation/practice_path_practice.dart';
import 'package:flutter_pecha/features/practice_path/presentation/screens/practice_path_screen.dart';
import 'package:flutter_pecha/features/practice_path/presentation/widgets/practice_path_trail.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final now = DateTime(2026, 12, 30, 9);

  PracticeCount counted(int total, {int today = 0, int goal = 100000}) =>
      PracticeCount(goal: goal, total: total - today).at(now).add(today);

  group('steps', () {
    test('follow the goal', () {
      expect(practicePathSteps(100000), [
        1000,
        10000,
        25000,
        50000,
        75000,
        100000,
      ]);
      expect(practicePathSteps(10000), [100, 1000, 2500, 5000, 7500, 10000]);
      expect(practicePathSteps(111111).last, 111111);
      expect(practicePathSteps(3), [1, 2, 3]);
      expect(practicePathSteps(1), [1]);
    });

    test('reached today: the furthest, and not again another day', () {
      expect(practicePathStepReachedToday(counted(999, today: 27)), null);
      expect(practicePathStepReachedToday(counted(1000, today: 1)), 1000);
      expect(practicePathStepReachedToday(counted(1000)), null);
      expect(practicePathStepReachedToday(counted(26000, today: 20000)), 25000);
    });

    test('how far to the step under way', () {
      final level = PracticePathLevel(counted(41227), isOpen: true);
      expect(level.current, 3);
      expect(level.currentProgress, closeTo(0.649, 0.001));
      expect(PracticePathLevel(counted(100000), isOpen: true).current, null);
    });
  });

  group('levels', () {
    const none = PracticeCount();
    List<bool> open(List<PracticeCount> counts, [Set<int> early = const {}]) =>
        [
          for (final level in practicePathLevels(counts, openedEarly: early))
            level.isOpen,
        ];

    test('open one after the other', () {
      expect(open([none, none, none]), [true, false, false]);
      expect(open([counted(99999), none, none]), [true, false, false]);
      expect(open([counted(100000), none, none]), [true, true, false]);
      expect(open([counted(500, goal: 500), none]), [true, true]);
    });

    test('stay open once begun, or opened early', () {
      expect(open([none, none, counted(1)]), [true, false, true]);
      expect(open([none, none, none], {1}), [true, true, false]);
    });
  });

  test('the practices follow the order of the text', () {
    expect(PracticePathPractice.values, [
      PracticePathPractice.refuge,
      PracticePathPractice.bodhicitta,
      PracticePathPractice.mandala,
      PracticePathPractice.vajrasattva,
      PracticePathPractice.guruYoga,
    ]);
  });

  group('screen', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await SharedPreferencesService.instance.clear();
    });

    Future<void> store(String key, PracticeCount count) =>
        SharedPreferencesService.instance.set(key, count.encode());

    Future<void> pump(
      WidgetTester tester, {
      Size size = const Size(360, 820),
      double textScale = 1,
    }) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder:
                (_, __) => const PracticePathScreen(
                  practices: PracticePathPractice.values,
                ),
          ),
          for (final practice in PracticePathPractice.values)
            GoRoute(
              path: '/${practice.name}',
              name: practice.routeName,
              builder: (_, state) => Text('${state.uri}'),
            ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [fourThoughtsClockProvider.overrideWithValue(() => now)],
          child: MaterialApp.router(
            routerConfig: router,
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

    testWidgets('the first time, only the first practice is open', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('Practice 1 / 5'), findsOneWidget);
      expect(find.text('Ready to start'), findsOneWidget);
      expect(find.byTooltip('Add or edit'), findsNothing);
      await tester.tap(find.text('Begin'));
      await tester.pumpAndSettle();
      expect(find.text('/refuge'), findsOneWidget);
    });

    testWidgets('a tap on a step tells how far it is', (tester) async {
      await store(StorageKeys.refugeCount, counted(41227, today: 27));
      await pump(tester);
      expect(find.text('41,227 / 100,000'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('50,000'));
      await tester.pumpAndSettle();
      expect(find.text('8,773 to go'), findsOneWidget);
      expect(find.text('27 today'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('10,000'));
      await tester.pumpAndSettle();
      expect(find.text('You reached this step'), findsOneWidget);
      expect(find.text('8,773 to go'), findsNothing);
      await tester.tap(find.text('Add manually'));
      await tester.pumpAndSettle();
      expect(find.text('/refuge?add=1'), findsOneWidget);
    });

    testWidgets('the plus adds or edits', (tester) async {
      await store(StorageKeys.refugeCount, counted(41227));
      await pump(tester);
      await tester.tap(find.byTooltip('Add or edit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(find.text('/refuge?edit=1'), findsOneWidget);
    });

    testWidgets('finishing one folds it and opens the next', (tester) async {
      await store(StorageKeys.refugeCount, counted(100000));
      await pump(tester);
      expect(find.text('100,000 completed'), findsOneWidget);
      expect(find.text('Practice 1 / 5'), findsNothing);
      expect(find.text('Practice 2 / 5'), findsOneWidget);
      expect(find.text('Begin'), findsOneWidget);
      // Its steps can be seen again, and folded.
      await tester.tap(find.text('100,000 completed'));
      await tester.pumpAndSettle();
      expect(find.text('Practice 1 / 5'), findsOneWidget);
      await tester.tap(find.text('Practice 1 / 5'));
      await tester.pumpAndSettle();
      expect(find.text('100,000 completed'), findsOneWidget);
    });

    testWidgets('a closed one opens after a question, and stays open', (
      tester,
    ) async {
      await pump(tester);
      final trail = find.byType(PracticePathTrail, skipOffstage: false).at(1);
      Future<void> tapFirstLocked() async {
        await tester.ensureVisible(trail);
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Open it now').first);
        await tester.pumpAndSettle();
      }

      await tapFirstLocked();
      expect(find.textContaining('It comes after Refuge'), findsOneWidget);
      await tester.tap(find.text('Not yet'));
      await tester.pumpAndSettle();
      expect(find.text('Opens after Refuge and prostrations'), findsOneWidget);

      await tapFirstLocked();
      await tester.tap(find.text('Open it now'));
      await tester.pumpAndSettle();
      expect(find.text('Opens after Refuge and prostrations'), findsNothing);
      await pump(tester);
      await tester.ensureVisible(trail);
      await tester.pumpAndSettle();
      expect(find.text('Opens after Refuge and prostrations'), findsNothing);
    });

    testWidgets('the bubble of the last step can be reached', (tester) async {
      await store(StorageKeys.refugeCount, counted(80000));
      await pump(tester, size: const Size(320, 568));
      await tester.scrollUntilVisible(
        find.bySemanticsLabel('100,000'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('100,000').first);
      await tester.pumpAndSettle();
      final bottom = tester.getBottomLeft(find.text('Continue')).dy;
      expect(bottom, lessThan(568));
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('/refuge'), findsOneWidget);
    });

    testWidgets('large text fits', (tester) async {
      await store(
        StorageKeys.refugeCount,
        counted(4122700, today: 27, goal: 9999999),
      );
      await pump(tester, size: const Size(320, 568), textScale: 2);
      expect(tester.takeException(), null);
    });
  });
}
