import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/l10n/generated/app_localizations.dart';
import 'package:flutter_pecha/core/storage/preferences_service.dart';
import 'package:flutter_pecha/features/home/presentation/widgets/home_practice_counts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesService.instance.clear();
  });

  Future<void> pump(
    WidgetTester tester, {
    List<BrandFeature> practices = const [
      BrandFeature.refuge,
      BrandFeature.bodhicitta,
      BrandFeature.mandala,
      BrandFeature.vajrasattva,
      BrandFeature.guruYoga,
    ],
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: HomePracticeCounts(practices: practices),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The one with its buttons shown is below its own title.
  void expectOpen(WidgetTester tester, String title, {String? next}) {
    expect(find.text('Begin'), findsOneWidget);
    final begin = tester.getCenter(find.text('Begin')).dy;
    expect(begin, greaterThan(tester.getCenter(find.text(title)).dy));
    if (next != null) {
      expect(begin, lessThan(tester.getCenter(find.text(next)).dy));
    }
  }

  testWidgets('one card is open, and it is remembered', (tester) async {
    await pump(tester);
    expectOpen(
      tester,
      'Refuge and prostrations',
      next: 'Cultivating bodhicitta',
    );
    await tester.tap(find.text('Mandala offering'));
    await tester.pumpAndSettle();
    expectOpen(tester, 'Mandala offering', next: 'Vajrasattva');
    expect(find.text('Not started yet'), findsNWidgets(5));

    await pump(tester);
    expectOpen(tester, 'Mandala offering', next: 'Vajrasattva');
    // Switched off since: the first opens.
    await pump(
      tester,
      practices: [BrandFeature.vajrasattva, BrandFeature.guruYoga],
    );
    expectOpen(tester, 'Vajrasattva', next: 'Guru yoga');
  });

  testWidgets('a practice on its own is open', (tester) async {
    await pump(tester, practices: [BrandFeature.guruYoga]);
    expectOpen(tester, 'Guru yoga');
  });
}
