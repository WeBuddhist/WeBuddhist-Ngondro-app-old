import 'package:flutter/material.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/screens/four_thoughts_screen.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_card.dart';
import 'package:flutter_pecha/features/mala/presentation/widgets/mantra_marquee.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'four_thoughts_harness.dart';

void main() {
  late FourThoughtsHarness harness;
  late FakeMusic music;
  setUp(() async {
    await FourThoughtsHarness.reset();
    harness = FourThoughtsHarness();
    music = harness.music;
  });

  group('fourThoughtOfDay', () {
    test('is the same all day and moves on at midnight', () {
      final morning = fourThoughtOfDay(DateTime(2026, 12, 24));
      expect(fourThoughtOfDay(DateTime(2026, 12, 24, 23, 59)), morning);
      expect(fourThoughtOfDay(DateTime(2026, 12, 25)), (morning + 1) % 4);
    });

    test('shows all four in four days', () {
      expect({
        for (var i = 0; i < 4; i++)
          fourThoughtOfDay(DateTime(2026, 12, 30 + i)),
      }, hasLength(4));
    });
  });

  final today = fourThoughtOfDay(DateTime(2026, 12, 24));
  FourThought after(int days) => fourThoughts[(today + days) % 4];

  Future<void> swipe(WidgetTester tester, {bool back = false}) async {
    await tester.fling(
      find.byType(PageView),
      Offset(back ? 300 : -300, 0),
      800,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a tap opens the practice, and Home stays on the thought shown', (
    tester,
  ) async {
    await harness.pump(tester);
    expect(heading(after(0)), findsOneWidget);
    await swipe(tester);
    expect(heading(after(1)), findsOneWidget);

    // On the image, away from the words.
    await tester.tapAt(const Offset(200, 60));
    await tester.pumpAndSettle();
    expect(find.byType(FourThoughtsScreen), findsOneWidget);
    expect(find.text('How long for each thought?'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(FourThoughtsScreen), findsNothing);
    expect(heading(after(1)), findsOneWidget);
  });

  testWidgets('the card moves on every 10 seconds and goes round', (
    tester,
  ) async {
    await harness.pump(tester);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(heading(after(0)), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(heading(after(1)), findsOneWidget);

    for (var i = 2; i <= 4; i++) {
      await tester.pump(fourThoughtsInterval);
      await tester.pumpAndSettle();
      expect(heading(after(i)), findsOneWidget);
    }
  });

  testWidgets('a swipe starts the 10 seconds again', (tester) async {
    await harness.pump(tester);
    await tester.pump(const Duration(seconds: 8));
    await swipe(tester);
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(heading(after(1)), findsOneWidget);
  });

  testWidgets('the card waits while the screen covers it', (tester) async {
    await harness.pump(tester);
    await tester.tapAt(const Offset(200, 60));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(heading(after(0)), findsOneWidget);
    await tester.pump(fourThoughtsInterval);
    await tester.pumpAndSettle();
    expect(heading(after(1)), findsOneWidget);
  });

  testWidgets('with animations off, the card moves only by swipe', (
    tester,
  ) async {
    await harness.pump(tester, reduceMotion: true);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(heading(after(0)), findsOneWidget);
    await swipe(tester);
    expect(heading(after(1)), findsOneWidget);
  });

  group('zoom', () {
    const asset = 'brand/ngondro/assets/thangka.jpg';

    Future<void> openImage(
      WidgetTester tester, {
      Size size = const Size(390, 844),
    }) async {
      // Before the screen: its fonts would try the network in real time.
      await tester.pumpWidget(const SizedBox());
      final context = tester.element(find.byType(SizedBox));
      await tester.runAsync(() async {
        for (final sharpness in [1, 3]) {
          await precacheImage(
            ResizeImage(
              const AssetImage(asset),
              width: size.width.toInt() * sharpness,
              policy: ResizeImagePolicy.fit,
            ),
            context,
          );
        }
      });
      await harness.pump(
        tester,
        location: '/thoughts',
        imageAsset: asset,
        size: size,
      );
      await tapAndWait(tester, find.text('Begin'));
      await tapAndWait(tester, find.byTooltip('Show thangka'));
    }

    double zoom(WidgetTester tester) =>
        tester
            .widget<InteractiveViewer>(find.byType(InteractiveViewer))
            .transformationController!
            .value
            .getMaxScaleOnAxis();

    Future<void> doubleTap(WidgetTester tester, Offset at) async {
      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 80));
      await tester.tapAt(at);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
    }

    for (final size in [const Size(390, 844), const Size(360, 640)]) {
      testWidgets('a pinch stays in the frame, clear of the verse, at $size', (
        tester,
      ) async {
        await openImage(tester, size: size);
        final viewer = find.byType(InteractiveViewer);
        final frame = tester.getRect(viewer);
        // The frame is the image itself, not the space around it.
        expect(frame.height / frame.width, closeTo(3200 / 2060, 0.01));
        final verse = tester.getRect(find.byType(MantraMarquee));
        expect(frame.bottom, lessThan(verse.top));
        expect(
          tester.getRect(find.byTooltip('Show verse')).bottom,
          lessThanOrEqualTo(frame.top),
        );

        final one = await tester.startGesture(
          frame.center - const Offset(20, 0),
        );
        final two = await tester.startGesture(
          frame.center + const Offset(20, 0),
        );
        for (var i = 0; i < 10; i++) {
          await one.moveBy(const Offset(-10, 0));
          await two.moveBy(const Offset(10, 0));
          await tester.pump();
        }
        await one.up();
        await two.up();
        // Past the wait for a second tap.
        await tester.pump(const Duration(milliseconds: 400));
        expect(zoom(tester), closeTo(3, 0.01));
        expect(tester.getRect(viewer), frame);
        expect(
          tester.widget<InteractiveViewer>(viewer).clipBehavior,
          Clip.hardEdge,
        );
        expect(tester.getRect(find.byType(MantraMarquee)), verse);
      });
    }

    testWidgets('a double tap zooms in, and out again', (tester) async {
      await openImage(tester);
      final spot = tester.getRect(find.byType(InteractiveViewer)).center;
      await doubleTap(tester, spot + const Offset(60, -80));
      expect(zoom(tester), closeTo(3, 0.01));
      await doubleTap(tester, spot);
      expect(zoom(tester), closeTo(1, 0.01));
    });
  });

  testWidgets('with animations off, the image has no moving verse', (
    tester,
  ) async {
    await harness.pump(tester, location: '/thoughts', reduceMotion: true);
    await tapAndWait(tester, find.text('Begin'));
    await tapAndWait(tester, find.byTooltip('Show thangka'));
    expect(find.byTooltip('Show verse'), findsOneWidget);
    expect(find.byType(MantraMarquee), findsNothing);
  });

  group('music', () {
    Future<void> tapSound(WidgetTester tester, {required bool on}) async {
      await tester.tap(find.byTooltip(on ? 'Turn sound on' : 'Turn sound off'));
      await tester.pumpAndSettle();
    }

    Future<void> openScreen(WidgetTester tester) async {
      await tester.tapAt(const Offset(200, 60));
      await tester.pumpAndSettle();
      expect(find.byType(FourThoughtsScreen), findsOneWidget);
    }

    Future<void> close(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(FourThoughtsScreen), findsNothing);
    }

    testWidgets('is off on Home until its button is tapped', (tester) async {
      await harness.pump(tester);
      expect(music.playing, isFalse);
      await tapSound(tester, on: true);
      expect(music.playing, isTrue);
      // The button doesn't open the screen under it.
      expect(find.byType(FourThoughtsScreen), findsNothing);
      await tapSound(tester, on: false);
      expect(music.playing, isFalse);
    });

    testWidgets('its button looks small but is easy to tap', (tester) async {
      await harness.pump(tester);
      final button = find.byTooltip('Turn sound on');
      expect(tester.getSize(find.byType(IconButton)), const Size.square(48));
      await tester.tapAt(tester.getCenter(button) + const Offset(22, 0));
      await tester.pumpAndSettle();
      expect(music.playing, isTrue);
    });

    testWidgets('plays while the screen is open, then stops at Home', (
      tester,
    ) async {
      await harness.pump(tester);
      await openScreen(tester);
      expect(music.playing, isTrue);
      await close(tester);
      expect(music.playing, isFalse);
      expect(find.byTooltip('Turn sound on'), findsOneWidget);
    });

    testWidgets('turned on at Home, goes on through the screen and back', (
      tester,
    ) async {
      await harness.pump(tester);
      await tapSound(tester, on: true);
      await openScreen(tester);
      expect(music.playing, isTrue);
      await close(tester);
      expect(music.playing, isTrue);
    });

    testWidgets('turned off in the screen, stays off at Home and next time', (
      tester,
    ) async {
      await harness.pump(tester);
      await tapSound(tester, on: true);
      await openScreen(tester);
      await tapSound(tester, on: false);
      expect(music.playing, isFalse);
      await close(tester);
      expect(music.playing, isFalse);
      await openScreen(tester);
      expect(music.playing, isFalse);
      await tapSound(tester, on: true);
      expect(music.playing, isTrue);
    });

    testWidgets('stops in the background and comes back', (tester) async {
      await harness.pump(tester);
      await openScreen(tester);
      final binding = tester.binding;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      expect(music.playing, isTrue);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      expect(music.playing, isFalse);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      expect(music.playing, isTrue);
    });

    testWidgets('stopped by something else, the button shows it', (
      tester,
    ) async {
      await harness.pump(tester);
      await openScreen(tester);
      music.changeElsewhere(false);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Turn sound on'), findsOneWidget);
      expect(music.playing, isFalse);
    });

    testWidgets('stops when Home goes away, as when changing tabs', (
      tester,
    ) async {
      await harness.pump(tester);
      await tapSound(tester, on: true);
      GoRouter.of(tester.element(find.byType(FourThoughtsCard))).go('/other');
      await tester.pumpAndSettle();
      expect(find.byType(FourThoughtsCard), findsNothing);
      expect(music.playing, isFalse);
    });

    testWidgets('a brand without music has no button', (tester) async {
      await harness.pump(tester, audioAsset: '');
      expect(find.byTooltip('Turn sound on'), findsNothing);
      await openScreen(tester);
      expect(find.byTooltip('Turn sound off'), findsNothing);
      expect(music.playing, isFalse);
    });
  });

  testWidgets('a brand without an image has nothing to open', (tester) async {
    await harness.pump(tester, location: '/thoughts', imageAsset: '');
    await tapAndWait(tester, find.text('Begin'));
    expect(find.byTooltip('Show thangka'), findsNothing);
    expect(heading(fourThoughts[0]), findsOneWidget);
  });
}
