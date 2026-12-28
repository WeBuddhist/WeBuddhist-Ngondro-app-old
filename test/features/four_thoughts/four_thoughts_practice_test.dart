import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pecha/core/theme/font_config.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts_practice.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/screens/four_thoughts_screen.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/mala/presentation/widgets/mantra_marquee.dart';
import 'package:flutter_pecha/features/more/data/models/user_stats_model.dart';
import 'package:flutter_pecha/features/more/domain/entities/user_stats.dart';
import 'package:flutter_test/flutter_test.dart';

import 'four_thoughts_harness.dart';

const _stats = UserStats(
  streak: StreakStats(current: 12, highest: 20, week: [1, 2, 4]),
  totalTimer: 0,
  totalAccumulated: 0,
  totalPracticeDays: 0,
  activeDays: 71,
);

void main() {
  late FourThoughtsHarness harness;
  setUp(() async {
    await FourThoughtsHarness.reset();
    harness = FourThoughtsHarness();
  });

  Finder button(String label) => find.widgetWithText(FourThoughtsButton, label);

  Future<void> begin(WidgetTester tester) async {
    await tapAndWait(tester, button('Begin'));
    await tapAndWait(tester, button('Begin'));
  }

  /// To the end of a one-minute thought.
  Future<void> letTimePass(WidgetTester tester) async {
    await tester.pump(const Duration(minutes: 1));
    await tester.pump(const Duration(seconds: 3));
  }

  Future<void> reflectOnAll(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await letTimePass(tester);
      await tapAndWait(
        tester,
        button(i < 3 ? 'Next thought' : 'Dedicate your practice'),
      );
    }
  }

  group('FourThoughtsPractice', () {
    final today = DateTime(2026, 12, 24, 23, 59);

    test('is kept until midnight, and the time for longer', () {
      final practice = const FourThoughtsPractice()
          .at(today)
          .copyWith(minutes: 3, done: 2, finished: true);
      expect(practice.at(DateTime(2026, 12, 24)), practice);
      final next = practice.at(DateTime(2026, 12, 25));
      expect((next.minutes, next.done, next.finished), (3, 0, false));
    });

    test('comes back as it was stored, and starts anew from nonsense', () {
      final practice = const FourThoughtsPractice()
          .at(today)
          .copyWith(minutes: 5, done: 1);
      expect(FourThoughtsPractice.decode(practice.encode()), practice);
      for (final broken in [null, '', '{}', '[]', '{"minutes":"3"}']) {
        expect(
          FourThoughtsPractice.decode(broken),
          const FourThoughtsPractice(),
        );
      }
      expect(
        FourThoughtsPractice.decode(
          '{"minutes":0,"day":"2026-12-24","done":9,"finished":false}',
        ),
        const FourThoughtsPractice(day: '2026-12-24', done: 4),
      );
    });
  });

  test('the total of days is read from the backend and kept', () {
    final stats = UserStatsModel.fromJson({
      'streak': {'current': 1, 'highest': 1, 'week': <int>[]},
      'active_days': 71,
    });
    expect(stats.toEntity().activeDays, 71);
    expect(UserStatsModel.fromJson(stats.toJson()).activeDays, 71);
  });

  testWidgets('from Begin to the streak', (tester) async {
    harness.streak.stats = _stats;
    await harness.pump(tester);
    expect(find.text('Practise today'), findsOneWidget);
    await begin(tester);

    for (var i = 0; i < 4; i++) {
      expect(heading(fourThoughts[i]), findsOneWidget);
      expect(button('Pause'), findsOneWidget);
      expect(find.byType(FourThoughtsHands), findsNothing);
      await letTimePass(tester);
      expect(harness.bell.rung, i + 1);
      expect(find.byType(FourThoughtsHands), findsOneWidget);
      await tapAndWait(
        tester,
        button(i < 3 ? 'Next thought' : 'Dedicate your practice'),
      );
    }
    expect(find.text(fourThoughtsDedication), findsOneWidget);
    expect(harness.streak.asked, 0);

    await tester.tap(button('Dedicate and finish'));
    await tester.pumpAndSettle();
    expect(harness.streak.asked, 1);
    expect(find.text('You practised today'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('days in a row'), findsOneWidget);
    expect(find.text('71'), findsOneWidget);
    // Monday to Sunday of this week.
    for (var day = 21; day <= 27; day++) {
      expect(find.text('$day'), findsOneWidget);
    }

    await tester.tap(button('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(FourThoughtsScreen), findsNothing);
    expect(find.text('You reflected on all four thoughts.'), findsOneWidget);
    expect(button('Reflect again'), findsOneWidget);
  });

  testWidgets('the time chosen is the time it takes, and is remembered', (
    tester,
  ) async {
    await harness.pump(tester);
    await tapAndWait(tester, button('Begin'));
    await tapAndWait(tester, find.text('3 minutes'));
    await tapAndWait(tester, button('Begin'));
    await tester.pump(const Duration(seconds: 170));
    expect(harness.bell.rung, 0);
    await tester.pump(const Duration(seconds: 10));
    expect(harness.bell.rung, 1);

    await harness.pump(tester, location: '/thoughts');
    await harness.pump(tester);
    expect(button('Continue'), findsOneWidget);
    harness.now = DateTime(2026, 12, 25);
    await harness.pump(tester);
    expect(
      find.text('Reflect on the four thoughts, about 12 minutes.'),
      findsOneWidget,
    );
  });

  testWidgets('Pause stops the time and Resume lets it go on', (tester) async {
    await harness.pump(tester);
    await begin(tester);
    await tester.pump(const Duration(seconds: 30));
    await tapAndWait(tester, button('Pause'));
    expect(find.text('Paused'), findsOneWidget);
    await tester.pump(const Duration(minutes: 5));
    expect(harness.bell.rung, 0);
    await tapAndWait(tester, button('Resume'));
    await tester.pump(const Duration(seconds: 20));
    expect(harness.bell.rung, 0);
    await tester.pump(const Duration(seconds: 10));
    expect(harness.bell.rung, 1);
  });

  testWidgets('the time stops while the app is out of view', (tester) async {
    await harness.pump(tester);
    await begin(tester);
    void go(List<AppLifecycleState> states) =>
        states.forEach(tester.binding.handleAppLifecycleStateChanged);
    const away = [AppLifecycleState.inactive, AppLifecycleState.hidden];
    const back = [AppLifecycleState.inactive, AppLifecycleState.resumed];

    go(away);
    await tester.pump(const Duration(minutes: 5));
    go(back);
    await tester.pump();
    expect(harness.bell.rung, 0);
    expect(button('Pause'), findsOneWidget);

    // Paused by hand, it stays paused.
    await tapAndWait(tester, button('Pause'));
    go(away);
    go(back);
    await tester.pump();
    expect(button('Resume'), findsOneWidget);
  });

  testWidgets('the time runs on, and rings, under the whole image', (
    tester,
  ) async {
    await harness.pump(tester);
    await begin(tester);
    await tapAndWait(tester, find.byTooltip('Show thangka'));
    expect(
      tester.widget<MantraMarquee>(find.byType(MantraMarquee)).text,
      fourThoughts[0].verse.join(' '),
    );
    expect(find.byTooltip('Turn sound off'), findsOneWidget);
    await letTimePass(tester);
    expect(harness.bell.rung, 1);
    expect(find.byType(MantraMarquee), findsOneWidget);

    // The phone's back closes the image, not the practice.
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(MantraMarquee), findsNothing);
    expect(button('Next thought'), findsOneWidget);
    await tapAndWait(tester, find.byTooltip('Show thangka'));
    await tapAndWait(tester, find.byTooltip('Show verse'));
    expect(button('Next thought'), findsOneWidget);
  });

  testWidgets('English takes the place of the Tibetan, and stays', (
    tester,
  ) async {
    await harness.pump(tester);
    await begin(tester);
    await tapAndWait(tester, find.text('Show English'));
    expect(find.text(fourThoughts[0].name), findsOneWidget);
    expect(find.text(fourThoughts[0].meaning), findsOneWidget);
    expect(heading(fourThoughts[0]), findsNothing);
    await letTimePass(tester);
    await tapAndWait(tester, button('Next thought'));
    expect(find.text(fourThoughts[1].meaning), findsOneWidget);
    await tapAndWait(tester, find.text('Show Tibetan'));
    expect(heading(fourThoughts[1]), findsOneWidget);
  });

  testWidgets('left halfway, it goes on from the next thought until midnight', (
    tester,
  ) async {
    await harness.pump(tester);
    await begin(tester);
    await letTimePass(tester);
    await tapAndWait(tester, button('Next thought'));
    await letTimePass(tester);
    await tester.tap(find.byTooltip('Leave'));
    await tester.pumpAndSettle();
    expect(find.text('Carry on when you can'), findsOneWidget);
    expect(
      find.text('2 of 4 thoughts done. They are kept until midnight.'),
      findsOneWidget,
    );

    // Also after the app was closed.
    await harness.pump(tester);
    await tapAndWait(tester, button('Continue'));
    expect(heading(fourThoughts[2]), findsOneWidget);

    harness.now = DateTime(2026, 12, 25);
    await harness.pump(tester);
    expect(button('Begin'), findsOneWidget);
  });

  testWidgets('left before the dedication, it goes on there', (tester) async {
    await harness.pump(tester);
    await begin(tester);
    await reflectOnAll(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('You practised today'), findsNothing);
    await tapAndWait(tester, button('Continue'));
    expect(button('Dedicate and finish'), findsOneWidget);
  });

  testWidgets('without an answer there are no numbers', (tester) async {
    await harness.pump(tester);
    await begin(tester);
    await reflectOnAll(tester);
    await tester.tap(button('Dedicate and finish'));
    await tester.pumpAndSettle();
    expect(find.text('You practised today'), findsOneWidget);
    expect(find.text('days in a row'), findsNothing);
    expect(button('Sign in to keep your practice days'), findsNothing);
    expect(button('Done'), findsOneWidget);
  });

  testWidgets('guests practise too, and are offered to sign in', (
    tester,
  ) async {
    harness.streak.stats = _stats;
    await harness.pump(tester, isGuest: true);
    await begin(tester);
    await reflectOnAll(tester);
    await tester.tap(button('Dedicate and finish'));
    await tester.pumpAndSettle();
    expect(harness.streak.asked, 0);
    expect(find.text('days in a row'), findsNothing);
    expect(button('Sign in to keep your practice days'), findsOneWidget);
  });

  testWidgets('with animations off, a minute is still a minute', (
    tester,
  ) async {
    await harness.pump(tester, reduceMotion: true);
    await begin(tester);
    await tester.pump(const Duration(seconds: 50));
    expect(harness.bell.rung, 0);
    await tester.pump(const Duration(seconds: 10));
    expect(harness.bell.rung, 1);
  });

  testWidgets('a reflection fits a phone, and its image never moves', (
    tester,
  ) async {
    // The font of the tests draws every letter as wide as it is high. The
    // Tibetan one has English letters too, close in width to the app's.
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
    // 720 x 1640 at 2x, with a status bar and three buttons below.
    final places = <Size, Rect>{};
    tester.view.padding = const FakeViewPadding(top: 34, bottom: 47);
    for (final size in [const Size(360, 820), const Size(390, 844)]) {
      await FourThoughtsHarness.reset();
      await harness.pump(tester, size: size);
      await begin(tester);
      for (var i = 0; i < 4; i++) {
        expect(
          tester
              .state<ScrollableState>(find.byType(Scrollable).last)
              .position
              .maxScrollExtent,
          0,
          reason: 'thought $i at $size',
        );
        final circle = tester.getSize(find.byTooltip('Show thangka'));
        expect(circle.height, greaterThanOrEqualTo(180));
        // In English it stays where it is, and so do the buttons.
        final place = tester.getRect(find.byTooltip('Show thangka'));
        final link = tester.getCenter(find.text('Show English'));
        await tapAndWait(tester, find.text('Show English'));
        expect(tester.getRect(find.byTooltip('Show thangka')), place);
        expect(tester.getCenter(find.text('Show Tibetan')).dy, link.dy);
        await tapAndWait(tester, find.text('Show Tibetan'));
        expect(place, places.putIfAbsent(size, () => place));
        await letTimePass(tester);
        await tapAndWait(
          tester,
          button(i < 3 ? 'Next thought' : 'Dedicate your practice'),
        );
      }
    }
  });

  // An overflow fails the test by itself.
  testWidgets('fits a small phone with large text', (tester) async {
    harness.streak.stats = _stats;
    await harness.pump(tester, textScale: 1.6, size: const Size(320, 568));
    await begin(tester);
    await tapAndWait(tester, find.text('Show English'));
    await tapAndWait(tester, find.byTooltip('Show thangka'));
    await tapAndWait(tester, find.byTooltip('Show verse'));
    await reflectOnAll(tester);
    await tester.tap(button('Dedicate and finish'));
    await tester.pumpAndSettle();
    expect(find.text('days in a row'), findsOneWidget);
  });
}
