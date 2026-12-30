import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pecha/core/l10n/generated/app_localizations.dart';
import 'package:flutter_pecha/core/storage/preferences_service.dart';
import 'package:flutter_pecha/core/storage/storage_keys.dart';
import 'package:flutter_pecha/core/theme/font_config.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/guru_yoga/domain/guru_yoga_text.dart';
import 'package:flutter_pecha/features/guru_yoga/presentation/providers/guru_yoga_providers.dart';
import 'package:flutter_pecha/features/guru_yoga/presentation/screens/guru_yoga_screen.dart';
import 'package:flutter_pecha/features/guru_yoga/presentation/widgets/guru_yoga_picture.dart';
import 'package:flutter_pecha/features/guru_yoga/presentation/widgets/guru_yoga_section.dart';
import 'package:flutter_pecha/features/mala/presentation/providers/mala_providers.dart';
import 'package:flutter_pecha/features/mala/presentation/services/mala_sound_player.dart';
import 'package:flutter_pecha/features/practice_count/domain/hands_free_settings.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/hands_free/hands_free_background.dart';
import 'package:flutter_pecha/features/practice_count/presentation/practice_entry.dart';
import 'package:flutter_pecha/features/practice_count/presentation/services/practice_voice.dart';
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

/// Four seconds long. Notes what it is asked to do.
class _FakeVoice implements PracticeVoice {
  @override
  final length = ValueNotifier<Duration?>(const Duration(seconds: 4));
  final log = <String>[];
  double speed = 0;
  String state = '';

  int get said => log.where((entry) => entry.startsWith('once')).length;

  @override
  void setSpeed(double speed) => this.speed = speed;

  @override
  void repeat() => log.add(state = 'repeat');

  @override
  void playOnce({double from = 0}) =>
      log.add(state = 'once ${from.toStringAsFixed(1)}');

  @override
  void pause() => state = 'paused';

  @override
  Future<void> dispose() async {}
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
  _FakeVoice? voice;
  final now = DateTime(2026, 12, 29, 9);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesService.instance.clear();
    bell = FakeBell();
    click = _FakeClick();
    voice = null;
  });

  Future<void> store({int total = 540, int today = 0}) =>
      SharedPreferencesService.instance.set(
        StorageKeys.guruYogaCount,
        PracticeCount(goal: 100000, total: total).at(now).add(today).encode(),
      );

  PracticeCount stored() => PracticeCount.decode(
    SharedPreferencesService.instance.getSync<String>(
      StorageKeys.guruYogaCount,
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
                body: SingleChildScrollView(child: GuruYogaSection()),
              ),
        ),
        GoRoute(
          path: '/guru-yoga',
          name: 'home-guru-yoga',
          builder:
              (_, state) => GuruYogaScreen(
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
          guruYogaVoiceProvider.overrideWithValue(voice),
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
  final counter = find.text('Tap after each mala');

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
    await tap(tester, button('Go to the mantra'));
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
    for (final text in [
      ...guruYogaVisualisation,
      ...guruYogaInvitation,
      guruYogaInvitationMantra,
      ...guruYogaBranches,
      ...guruYogaPrayer,
      ...guruYogaEmpowerments,
      ...guruYogaLetters,
      guruYogaMantra,
      ...guruYogaDedication,
    ]) {
      expect(text.contains('\u0FB0'), isFalse, reason: text);
      expect(text.contains('་་'), isFalse, reason: text);
    }
  });

  testWidgets('from the first time, through the four parts, to the end', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Not started yet'), findsOneWidget);
    await tap(tester, button('Begin'));
    await tester.enterText(find.byType(TextField).first, '500');
    await tap(tester, button('Start'));

    expect(find.text('1 / 4'), findsOneWidget);
    await tap(tester, button('Next'));
    expect(find.text('Invite'), findsOneWidget);
    await tap(tester, button('Next'));
    expect(find.text('Offer'), findsOneWidget);
    expect(find.text('Pray'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('2 / 4'), findsOneWidget);
    await tap(tester, button('Next'));
    await tap(tester, button('Next'));
    expect(find.text('Receive'), findsOneWidget);
    await tap(tester, button('Recite the mantra'));

    await tap(tester, counter);
    expect((stored().today, stored().total, bell.rung), (108, 608, 1));
    await tap(tester, find.text('1 mantra'));
    await tap(tester, find.text('Tap after each mantra'));
    expect((stored().today, bell.rung), (109, 1));
    await tap(tester, find.text('Undo'));
    await tap(tester, find.text('Undo'));
    expect((stored().today, stored().total), (0, 500));

    await tap(tester, button('Add manually'));
    await tap(tester, find.text('5 malas'));
    await tap(tester, button('Add 540'));
    expect(stored().total, 1040);
    await tap(tester, button('Finish'));
    expect(find.byType(PracticeCountSummary), findsOneWidget);
    await tap(tester, button('Keep counting'));
    await tap(tester, button('Finish'));
    await tap(tester, button('Finish'));
    expect(find.text('1,040 / 100,000'), findsOneWidget);
    expect(find.text('540 today'), findsOneWidget);
  });

  testWidgets('what a tap counts is kept, and a mala in between still rings', (
    tester,
  ) async {
    await store(today: 100);
    await pump(tester);
    await openCounting(tester);
    await tap(tester, counter);
    expect((stored().today, bell.rung), (208, 1));
    await tap(tester, find.text('1 mantra'));
    await pump(tester);
    await openCounting(tester);
    expect(find.text('Tap after each mantra'), findsOneWidget);
  });

  testWidgets('hands-free: a click for each mantra, a bell for each mala', (
    tester,
  ) async {
    await store();
    await pump(tester);
    await openHandsFree(tester);
    expect(find.text('3 s'), findsOneWidget);
    expect(find.text('About 5 minutes for 1 mala'), findsOneWidget);
    await tap(tester, find.text('3 malas'));
    expect(find.text('About 16 minutes for 3 malas'), findsOneWidget);
    await tap(tester, find.byTooltip('Pace: less time'));
    expect(find.text('2 s'), findsOneWidget);
    await press(tester, button('Start'));
    await press(tester, button('Start now'));
    expect((bell.rung, click.clicks), (1, 0));
    expect(find.text('Mala 1 / 3'), findsOneWidget);
    await wait(tester, 10);
    expect((bell.rung, click.clicks, stored().today), (1, 5, 5));
    expect(find.text('/ 108'), findsOneWidget);

    await press(tester, button('Pause'));
    expect(find.text('The mala goes on from here'), findsOneWidget);
    await press(tester, find.byTooltip('One mantra more'));
    expect(stored().today, 6);
    await press(tester, button('Resume'));
    await wait(tester, 102 * 2);
    expect((bell.rung, stored().today), (2, 108));
    expect(find.text('Mala 2 / 3'), findsOneWidget);
    await wait(tester, 216 * 2);
    expect(stored().today, 324);
    expect(find.text('mantras done'), findsOneWidget);
    expect(button('3 more malas'), findsOneWidget);
    await wait(tester, 10);
    await press(tester, button('Dedicate'));
    await tester.pumpAndSettle();
    expect(find.byType(PracticeCountSummary), findsOneWidget);
    expect(
      HandsFreeSettings.decode(
        SharedPreferencesService.instance.getSync<String>(
          StorageKeys.guruYogaHandsFree,
        ),
        usual: const HandsFreeSettings.mantras(),
      ),
      const HandsFreeSettings.mantras(pace: 2, target: 324),
    );
  });

  testWidgets(
    'the voice repeats while people count, at the speed they choose',
    (tester) async {
      final heard = voice = _FakeVoice();
      await store();
      await pump(tester);
      await openCounting(tester);
      expect((heard.state, heard.speed), ('repeat', 1));
      await tap(tester, counter);
      expect((stored().today, heard.log.join()), (108, 'repeat'));

      await tap(tester, find.text('1×'));
      await tap(tester, find.text('1.25×'));
      expect(heard.speed, 1.25);
      expect(find.text('0.75×'), findsNothing);
      await tap(tester, find.byTooltip('Turn the chanting off'));
      expect(heard.state, 'paused');
      expect(find.text('1.25×'), findsNothing);

      // Both are kept.
      await pump(tester);
      await openCounting(tester);
      expect((heard.state, heard.speed), ('paused', 1.25));
      await tap(tester, find.byTooltip('Turn the chanting on'));
      expect(heard.state, 'repeat');
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      expect(heard.state, 'paused');
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      expect(heard.state, 'repeat');
      await tap(tester, button('Add manually'));
      expect(heard.state, 'paused');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(heard.state, 'repeat');
    },
  );

  testWidgets('hands-free: each time the voice ends, a mantra counts', (
    tester,
  ) async {
    final heard = voice = _FakeVoice();
    await store();
    await pump(tester);
    await openHandsFree(tester);
    expect(heard.state, 'paused');
    expect(find.text('About 7 minutes for 1 mala'), findsOneWidget);
    await tap(tester, find.byTooltip('Slower'));
    expect(find.text('About 10 minutes for 1 mala'), findsOneWidget);
    await tap(tester, find.text('Bell only'));
    expect(find.text('3 s'), findsOneWidget);
    await tap(tester, find.text('Chanting'));
    await tap(tester, find.byTooltip('Faster'));

    await press(tester, button('Start'));
    expect(heard.said, 0);
    await press(tester, button('Start now'));
    expect((heard.said, bell.rung), (1, 1));
    await wait(tester, 10);
    expect((stored().today, heard.said, click.clicks), (2, 3, 0));

    // Paused in the middle, it goes on from there.
    await press(tester, button('Pause'));
    expect(heard.state, 'paused');
    await press(tester, find.byTooltip('Faster'));
    await press(tester, find.byTooltip('Faster'));
    expect((heard.speed, heard.state), (1.5, 'paused'));
    await press(tester, find.byTooltip('Slower'));
    await press(tester, find.byTooltip('Slower'));
    await press(tester, button('Resume'));
    expect(heard.state, 'once 0.5');
    await wait(tester, 2);
    expect(stored().today, 3);

    // Off, it keeps the pace in seconds, with clicks.
    await press(tester, find.byTooltip('Turn the chanting off'));
    expect(heard.state, 'paused');
    await wait(tester, 6);
    expect((stored().today, click.clicks), (5, 2));
    await press(tester, find.byTooltip('Turn the chanting on'));
    expect(heard.state, startsWith('once'));
    await wait(tester, 103 * 4 + 1);
    expect(find.text('Rest for a moment'), findsOneWidget);
    expect((stored().today, heard.state), (108, 'paused'));
    await wait(tester, 10);
    await press(tester, find.byTooltip('Leave'));
    await tester.pumpAndSettle();
    expect(heard.state, 'repeat');
  });

  testWidgets('fits a phone in both languages, and the picture never moves', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final font = File('assets/fonts/WBTibetanUchen.ttf').readAsBytes();
      for (final family in [
        'WBTibetanUchen',
        // The labels': the square letters of tests wrap them.
        'Roboto',
        AppFontConfig.getFontFamily('en', FontType.content),
      ]) {
        await (FontLoader(family)
          ..addFont(font.then(ByteData.sublistView))).load();
      }
    });
    voice = _FakeVoice();
    await store();
    await pump(tester);
    tester.view.padding = const FakeViewPadding(top: 34, bottom: 47);
    for (final language in ['Tibetan', 'English']) {
      await tap(tester, button('Continue'));
      await chooseLanguage(tester, language);
      for (var part = 1; part <= 4; part++) {
        expect(scrollExtent(tester), 0, reason: '$language, part $part');
        await tap(tester, find.byType(FourThoughtsButton).last);
      }
      expect(scrollExtent(tester), 0, reason: '$language, counting');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
    await openHandsFree(tester);
    expect(scrollExtent(tester), 0);
    await press(tester, button('Start'));
    final place = tester.getRect(find.byType(GuruYogaPicture));
    expect(place.height, greaterThanOrEqualTo(180));
    void check(String text) {
      expect(find.text(text), findsOneWidget);
      expect(
        tester.getRect(find.byType(GuruYogaPicture)),
        rectMoreOrLessEquals(place, epsilon: 0.1),
        reason: text,
      );
      expect(scrollExtent(tester), 0);
    }

    await press(tester, button('Start now'));
    check('Recite');
    await press(tester, button('Pause'));
    check('Paused');
    await press(tester, button('Resume'));
    await wait(tester, 108 * 4);
    check('Rest for a moment');
    await wait(tester, 10);
    await press(tester, button('Dedicate'));
    await tester.pumpAndSettle();
    expect(scrollExtent(tester), 0);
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
      voice = _FakeVoice();
      await store();
      await pump(tester, size: size, textScale: scale, locale: Locale(locale));
      await tap(tester, find.byType(FourThoughtsButton));
      for (var part = 0; part < 4; part++) {
        await tap(tester, find.byType(FourThoughtsButton).last);
      }
      final handsFree =
          AppLocalizations.of(
            tester.element(find.byType(GuruYogaScreen)),
          )!.hands_free;
      await tap(tester, find.text(handsFree));
      await press(tester, find.byType(FourThoughtsButton));
      await press(tester, find.byType(FourThoughtsButton));
      await wait(tester, 3);
      await press(tester, find.byType(FourThoughtsButton));
      expect(find.byType(FourThoughtsButton), findsNWidgets(2));
      await press(tester, find.byType(FourThoughtsButton).first);
      await tester.pumpAndSettle();
    });
  }
}
