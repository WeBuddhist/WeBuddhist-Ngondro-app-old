import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/storage/preferences_service.dart';
import 'package:flutter_pecha/core/storage/storage_keys.dart';
import 'package:flutter_pecha/features/auth/presentation/screens/splash_screen.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts_launch.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final prefs = SharedPreferencesService.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await prefs.clear();
  });

  Future<void> launch(WidgetTester tester, {bool playIntro = true}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(
          key: UniqueKey(),
          fourThoughts: true,
          playIntro: playIntro,
        ),
      ),
    );
    await tester.pump();
  }

  double opacityOf(WidgetTester tester, String text) =>
      tester
          .widget<Opacity>(
            find
                .ancestor(of: find.text(text), matching: find.byType(Opacity))
                .first,
          )
          .opacity;

  test('there is a launch line for each thought', () {
    expect(fourThoughtsLaunchLines, hasLength(fourThoughts.length));
  });

  test('Tibetan reads the heading, other languages the English line', () {
    expect(launchThought(1, tibetan: true), fourThoughts[1].heading);
    expect(launchThought(1, tibetan: false), fourThoughtsLaunchLines[1]);
  });

  testWidgets('each launch shows the next thought, round and round', (
    tester,
  ) async {
    for (final line in [
      ...fourThoughtsLaunchLines,
      fourThoughtsLaunchLines.first,
    ]) {
      await launch(tester);
      expect(find.text(line), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    }
  });

  testWidgets('a splash after launch stays on the same thought', (
    tester,
  ) async {
    await prefs.set(StorageKeys.fourThoughtsLaunch, 2);
    await launch(tester, playIntro: false);
    expect(find.text(fourThoughtsLaunchLines[2]), findsOneWidget);
    expect(prefs.getSync<int>(StorageKeys.fourThoughtsLaunch), 2);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('the name gives way to the thought', (tester) async {
    await launch(tester);
    final line = fourThoughtsLaunchLines.first;
    // Without a brand file the name is WeBuddhist.
    await tester.pump(const Duration(milliseconds: 800));
    expect(opacityOf(tester, 'WeBuddhist'), 1);
    expect(opacityOf(tester, line), 0);
    await tester.pump(const Duration(milliseconds: 1150));
    expect(opacityOf(tester, 'WeBuddhist'), 0);
    expect(opacityOf(tester, line), 1);
    await tester.pump(const Duration(seconds: 3));
  });
}
