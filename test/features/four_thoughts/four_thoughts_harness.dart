import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/error/failures.dart';
import 'package:flutter_pecha/core/l10n/generated/app_localizations.dart';
import 'package:flutter_pecha/core/storage/preferences_service.dart';
import 'package:flutter_pecha/features/auth/presentation/providers/auth_notifier.dart';
import 'package:flutter_pecha/features/auth/presentation/providers/state_providers.dart';
import 'package:flutter_pecha/features/auth/presentation/state/auth_state.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/screens/four_thoughts_screen.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/services/four_thoughts_recording.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_card.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_practice_section.dart';
import 'package:flutter_pecha/features/home/domain/repositories/home_repository.dart';
import 'package:flutter_pecha/features/home/presentation/providers/use_case_providers.dart';
import 'package:flutter_pecha/features/more/domain/entities/user_stats.dart';
import 'package:flutter_pecha/features/more/domain/repositories/user_stats_repository.dart';
import 'package:flutter_pecha/features/more/presentation/providers/use_case_providers.dart';
import 'package:flutter_pecha/features/timer/presentation/services/timer_sound_player.dart';
import 'package:flutter_pecha/shared/utils/helper_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Five minutes for each thought, in the time of the test.
class FakeRecording implements FourThoughtsRecording {
  static const length = Duration(minutes: 5);
  static const _step = Duration(seconds: 1);

  /// Every file started, in order.
  final started = <String>[];
  Timer? _timer;

  @override
  final ValueNotifier<RecordingStatus> status = ValueNotifier(
    RecordingStatus.stopped,
  );

  @override
  final ValueNotifier<double> progress = ValueNotifier(0);

  @override
  void start(String asset) {
    started.add(asset);
    progress.value = 0;
    status.value = RecordingStatus.playing;
    _run();
  }

  void _run() {
    _timer?.cancel();
    _timer = Timer.periodic(_step, (_) {
      final next = progress.value + _step.inSeconds / length.inSeconds;
      progress.value = next > 0.9999 ? 1 : next;
      if (progress.value < 1) return;
      _timer?.cancel();
      status.value = RecordingStatus.ended;
    });
  }

  @override
  void pause() {
    _timer?.cancel();
    if (status.value == RecordingStatus.playing) {
      status.value = RecordingStatus.stopped;
    }
  }

  @override
  void resume() {
    status.value = RecordingStatus.playing;
    _run();
  }

  @override
  Future<void> dispose() async => _timer?.cancel();
}

class FakeBell implements TimerBellPlayer {
  int rung = 0;

  @override
  Future<void> init() async {}

  @override
  Future<void> play() async => rung++;

  @override
  Future<void> dispose() async {}
}

class _Auth extends StateNotifier<AuthState> implements AuthNotifier {
  _Auth(super.state);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The backend: counts how often it is asked, and answers [stats], or fails
/// without any.
class FakeStreak implements UserStatsRepositoryInterface {
  UserStats? stats;
  int asked = 0;

  /// Holds the answer back.
  Future<void>? wait;
  late final StreakRepositoryInterface home = _FakeHomeStreak(this);

  @override
  Future<Either<Failure, UserStats>> refreshUserStats() async {
    await wait;
    final stats = this.stats;
    return stats == null ? const Left(NetworkFailure('off')) : Right(stats);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHomeStreak implements StreakRepositoryInterface {
  _FakeHomeStreak(this._streak);

  final FakeStreak _streak;

  @override
  Future<Either<Failure, Unit>> refreshStreak() async {
    _streak.asked++;
    return const Right(unit);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Home with the four thoughts on it, and their screen.
class FourThoughtsHarness {
  final recording = FakeRecording();
  final bell = FakeBell();
  final streak = FakeStreak();

  /// A Thursday.
  DateTime now = DateTime(2026, 12, 24, 9);

  /// Call in setUp: nothing kept from another test.
  static Future<void> reset() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesService.instance.clear();
  }

  Future<void> pump(
    WidgetTester tester, {
    String location = '/home',
    String imageAsset = 'missing.jpg',
    List<String> audio = const ['1.mp3', '2.mp3', '3.mp3', '4.mp3'],
    double textScale = 1,
    bool reduceMotion = false,
    bool isGuest = false,
    Size size = const Size(390, 844),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: '/home',
          builder:
              (_, __) => Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      FourThoughtsCard(
                        height: size.height * 0.6,
                        now: now,
                        imageAsset: imageAsset,
                      ),
                      const FourThoughtsPracticeSection(),
                    ],
                  ),
                ),
              ),
        ),
        GoRoute(path: '/other', builder: (_, __) => const SizedBox()),
        GoRoute(
          path: '/thoughts',
          name: 'home-four-thoughts',
          builder: (_, __) => FourThoughtsScreen(imageAsset: imageAsset),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          authProvider.overrideWith(
            (ref) => _Auth(
              AuthState(isLoggedIn: true, isLoading: false, isGuest: isGuest),
            ),
          ),
          fourThoughtsClockProvider.overrideWithValue(() => now),
          fourThoughtsAudioProvider.overrideWithValue(audio),
          fourThoughtsRecordingProvider.overrideWithValue(recording),
          fourThoughtsBellProvider.overrideWithValue(bell),
          userStatsRepositoryProvider.overrideWithValue(streak),
          streakDomainRepositoryProvider.overrideWithValue(streak.home),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder:
              (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(textScale),
                  disableAnimations: reduceMotion,
                ),
                child: child!,
              ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}

Finder heading(FourThought thought) =>
    find.text(withTibetanLineBreakOpportunities(thought.heading));

/// Taps, then waits a second. Not pumpAndSettle, which would run a
/// recording to its end.
Future<void> tapAndWait(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

/// Picks the language of the practice at the top of the page.
Future<void> chooseLanguage(WidgetTester tester, String language) async {
  await tapAndWait(tester, find.byTooltip('Language'));
  await tapAndWait(tester, find.text(language));
}
