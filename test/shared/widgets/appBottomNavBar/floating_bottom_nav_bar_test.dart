import 'package:flutter/material.dart';
import 'package:flutter_pecha/shared/widgets/appBottomNavBar/app_bottom_nav_item.dart';
import 'package:flutter_pecha/shared/widgets/appBottomNavBar/floating_bottom_nav_bar.dart';
import 'package:flutter_test/flutter_test.dart';

const _maroon = Color(0xFF5A1824);

void main() {
  final items = [
    for (final (index, label) in ['Home', 'Practice', 'Connect', 'Me'].indexed)
      AppBottomBarItemModel<int>(
        type: index,
        label: label,
        selectedWidget: null,
        selectedIconData: Icons.circle,
        unSelectedIconData: Icons.circle_outlined,
      ),
  ];

  Future<void> pump(
    WidgetTester tester, {
    int selected = 0,
    ValueChanged<int>? onChanged,
    VoidCallback? onPageTap,
    Brightness brightness = Brightness.light,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: Scaffold(
          extendBody: true,
          body: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onPageTap,
            child: ListView(
              children: [
                for (var i = 0; i < 20; i++)
                  SizedBox(height: 80, child: Text('Row $i')),
              ],
            ),
          ),
          bottomNavigationBar: FloatingBottomNavBar<int>(
            items: items,
            type: selected,
            onChanged: onChanged ?? (_) {},
            selectedColor: _maroon,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Color? colorOf(WidgetTester tester, String label) =>
      tester.widget<Text>(find.text(label)).style?.color;

  testWidgets('floats clear of the edges, with the page behind it', (
    tester,
  ) async {
    await pump(tester);

    final page = tester.getRect(find.byType(ListView));
    final bar = tester.getRect(find.byType(BackdropFilter));
    expect(bar.bottom, lessThan(page.bottom));
    expect(bar.left, greaterThan(page.left));
    expect(bar.height, lessThan(80));
  });

  testWidgets('the last row can be scrolled clear of the bar', (tester) async {
    await pump(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -5000));
    await tester.pumpAndSettle();

    expect(
      tester.getRect(find.text('Row 19')).bottom,
      lessThan(tester.getRect(find.byType(BackdropFilter)).top),
    );
  });

  testWidgets('a tap picks a tab, and beside the bar reaches the page', (
    tester,
  ) async {
    int? picked;
    var pageTaps = 0;
    await pump(
      tester,
      onChanged: (index) => picked = index,
      onPageTap: () => pageTaps++,
    );
    await tester.tap(find.text('Connect'));
    expect(picked, 2);
    expect(pageTaps, 0);

    final bar = tester.getRect(find.byType(BackdropFilter));
    await tester.tapAt(Offset(bar.left - 6, bar.center.dy));
    expect(pageTaps, 1);
  });

  testWidgets('the grey pill sits behind the selected tab', (tester) async {
    for (var selected = 0; selected < items.length; selected++) {
      await pump(tester, selected: selected);
      final pill = tester.getRect(
        find.descendant(
          of: find.byType(FractionallySizedBox),
          matching: find.byType(DecoratedBox),
        ),
      );
      final label = tester.getRect(find.text(items[selected].label));
      expect(pill.center.dx, moreOrLessEquals(label.center.dx, epsilon: 1));
      expect(colorOf(tester, items[selected].label), _maroon);
    }
    expect(colorOf(tester, 'Home'), isNot(_maroon));
  });

  testWidgets('is white on the dark theme', (tester) async {
    await pump(tester, brightness: Brightness.dark);
    expect(colorOf(tester, 'Home'), Colors.white);
  });
}
