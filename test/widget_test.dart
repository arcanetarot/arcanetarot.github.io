import 'dart:ui';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:neon_arcane_tarot/main.dart';
import 'package:neon_arcane_tarot/src/arcane_style.dart';
import 'package:neon_arcane_tarot/src/deck.dart';
import 'package:neon_arcane_tarot/src/reading_store.dart';

Future<ReadingStore> startApp(WidgetTester tester, {double width = 390}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 844);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({});
  final store = ReadingStore(await SharedPreferences.getInstance())..restore();
  await tester.pumpWidget(NeonArcaneApp(store: store));
  await tester.tap(find.text('Enter the world of wisdom'));
  await tester.pumpAndSettle();
  return store;
}

Future<void> tapText(WidgetTester tester, String text) async {
  final control = find.text(text);
  await tester.ensureVisible(control);
  await tester.tap(control);
  await tester.pumpAndSettle();
}

void main() {
  test('deck contains 78 unique cards and spreads draw without repeats', () {
    expect(deck, hasLength(78));
    expect(cardsById, hasLength(78));
    expect(deck.where((card) => card.suit == Suit.major), hasLength(22));
    for (final spread in Spread.values) {
      expect(
        drawSpread(spread, Random(42)).toSet(),
        hasLength(spread.positions.length),
      );
    }
  });

  testWidgets('daily card is saved once and can be revisited', (tester) async {
    final store = await startApp(tester);
    await tapText(tester, 'Daily Card');
    await tapText(tester, 'Reveal card');
    final name = store.readings.single.cards.single.name;
    expect(find.text(name), findsOneWidget);
    await tapText(tester, 'View reading');
    expect(find.text(name), findsOneWidget);
    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is DiamondIcon && widget.label == 'Back',
      ),
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'Daily Card');
    expect(find.text(name), findsOneWidget);
    expect(store.readings, hasLength(1));
    final restored = ReadingStore(await SharedPreferences.getInstance())
      ..restore();
    expect(restored.dailyFor(DateTime.now())?.cards.single.name, name);
  });

  testWidgets('three-card spread reveals, stores and filters a reading', (
    tester,
  ) async {
    final store = await startApp(tester, width: 320);
    await tapText(tester, 'Tarot\nSpreads');
    await tapText(tester, '3');
    await tapText(tester, 'Reveal card');
    await tapText(tester, 'Reveal next card');
    await tapText(tester, 'Reveal next card');
    expect(store.readings.single.cards.toSet(), hasLength(3));
    await tapText(tester, 'View reading');
    expect(find.text('Your spread'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tester.tap(
        find.byWidgetPredicate(
          (widget) => widget is DiamondIcon && widget.label == 'Back',
        ),
      );
      await tester.pumpAndSettle();
    }
    await tapText(tester, 'Reading\nHistory');
    expect(find.text('Three cards'), findsOneWidget);
    await tapText(tester, 'Daily');
    expect(find.text('No readings for this spread'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
