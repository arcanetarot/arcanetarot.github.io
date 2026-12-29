import 'dart:convert';
import 'dart:math';
import 'dart:ui' show Locale;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' show TextField, DropdownButton;
import 'package:neon_arcane_tarot/src/localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:neon_arcane_tarot/main.dart';
import 'package:neon_arcane_tarot/src/arcane_style.dart';
import 'package:neon_arcane_tarot/src/deck.dart';
import 'package:neon_arcane_tarot/src/reading_store.dart';

Future<ReadingStore> startApp(
  WidgetTester tester, {
  double width = 390,
  List<String> history = const [],
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 844);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({'readings.v1': history});
  final store = ReadingStore(await SharedPreferences.getInstance())..restore();
  await tester.pumpWidget(NeonArcaneApp(store: store));
  await tapText(tester, 'Enter the world of wisdom');
  return store;
}

Future<void> tapText(WidgetTester tester, String text) async {
  final control = find.text(text);
  await tester.ensureVisible(control);
  await tester.tap(control);
  await tester.pumpAndSettle();
}

Future<void> goBack(WidgetTester tester) async {
  await tester.tap(
    find.byWidgetPredicate(
      (widget) => widget is DiamondIcon && widget.label == tr('Back'),
    ),
  );
  await tester.pumpAndSettle();
}

class _FixedIndex implements Random {
  const _FixedIndex(this.index);

  final int index;

  @override
  int nextInt(int max) {
    if (index < 0 || index >= max) throw RangeError.range(index, 0, max - 1);
    return index;
  }

  @override
  bool nextBool() => throw UnsupportedError('This draw only needs an index');

  @override
  double nextDouble() =>
      throw UnsupportedError('This draw only needs an index');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all 78 unique card illustrations are bundled and readable', () async {
    expect(deck, hasLength(78));
    expect(cardsById, hasLength(78));
    for (final suit in Suit.values) {
      expect(
        deck.where((card) => card.suit == suit),
        hasLength(suit == Suit.major ? 22 : 14),
      );
    }

    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final files = manifest.listAssets().where(
      (path) => path.startsWith('assets/cards/'),
    );
    expect(files, unorderedEquals(deck.map((card) => card.image)));
    for (final card in deck) {
      expect(
        (await rootBundle.load(card.image)).lengthInBytes,
        greaterThan(12),
      );
    }
  });

  test('personal daily draws can choose every card', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ReadingStore(await SharedPreferences.getInstance())
      ..restore();
    final date = DateTime(2026, 12, 15);
    expect([
      for (var index = 0; index < deck.length; index++)
        store.pickDaily(date, _FixedIndex(index)).cards.single,
    ], orderedEquals(deck));

    final first = store.pickDaily(date, const _FixedIndex(0));
    await store.save(first);
    expect(store.pickDaily(date, const _FixedIndex(1)), same(first));

    final tomorrow = DateTime(2026, 12, 16);
    final second = store.pickDaily(tomorrow, const _FixedIndex(1));
    await store.save(second);
    expect(second.cards.single, isNot(first.cards.single));
    expect(store.readings, [second, first]);
  });

  test(
    'wallet grants daily bonus once and preserves unlocked topics',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = ReadingStore(prefs)..restore();
      final today = DateTime.now();
      await store.claimDailyBonus(today);
      final before = store.balance;
      await store.claimDailyBonus(today);
      expect(store.balance, before);
      final reading = Reading(Spread.daily, today, [
        deck.first,
      ], personalDaily: true);
      await store.unlock(reading, 'love');
      expect(store.balance, before - 3);
      await store.unlock(reading, 'love');
      expect(store.balance, before - 3);
      final restored = ReadingStore(prefs)..restore();
      expect(restored.isUnlocked(reading, 'love'), isTrue);
      expect(restored.balance, before - 3);
      expect(await restored.spend(10000, 'Too expensive'), isFalse);
    },
  );

  test('personal question survives saving and restoring a reading', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = ReadingStore(prefs)..restore();
    final reading = Reading(
      Spread.three,
      DateTime.now(),
      deck.take(3).toList(),
      question: 'What should I consider?',
    );
    await store.save(reading);
    final restored = ReadingStore(prefs)..restore();
    expect(restored.readings.single.question, 'What should I consider?');
    expect(
      restored.readings.single.cards.map((card) => card.id),
      reading.cards.map((card) => card.id),
    );
  });

  testWidgets('personal question is saved and appears in the result', (
    tester,
  ) async {
    final store = await startApp(tester);
    await tapText(tester, 'Tarot\nSpreads');
    await tapText(tester, 'Personal question · free preview');
    await tester.enterText(find.byType(TextField), 'What can I learn?');
    await tester.pumpAndSettle();
    await tapText(tester, 'Create reading');
    for (var i = 0; i < 3; i++) {
      await tapText(tester, i == 0 ? 'Reveal card' : 'Reveal next card');
    }
    await tapText(tester, 'View reading');
    expect(find.text('What can I learn?'), findsOneWidget);
    expect(store.readings.single.question, 'What can I learn?');
    expect(store.balance, 63);
  });

  test('Russian names and meanings cover the whole deck', () {
    russian = true;
    for (final card in deck) {
      expect(cardName(card), isNot(card.name));
      expect(tr(card.meaning), isNot(card.meaning));
      expect(tr(card.theme), isNot(card.theme));
    }
    russian = false;
  });

  testWidgets('language follows device and manual selection is saved', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localeTestValue = const Locale('ru');
    addTearDown(tester.binding.platformDispatcher.clearLocaleTestValue);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = ReadingStore(prefs)..restore();
    await tester.pumpWidget(NeonArcaneApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('Добро пожаловать в'), findsOneWidget);
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();
    expect(find.text('Welcome to'), findsOneWidget);
    expect(prefs.getString('language.v1'), 'en');
    tester.binding.platformDispatcher.localeTestValue = const Locale('ru');
    await tester.pumpAndSettle();
    expect(find.text('Welcome to'), findsOneWidget);
  });

  testWidgets('Russian daily card and shop fit a narrow screen', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 700);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      'language.v1': 'ru',
      'entered.v1': true,
    });
    final store = ReadingStore(await SharedPreferences.getInstance())
      ..restore();
    await tester.pumpWidget(NeonArcaneApp(store: store));
    await tester.pumpAndSettle();
    await tapText(tester, 'Карта дня');
    await tapText(tester, 'Открыть карту');
    await tapText(tester, 'Посмотреть расклад');
    expect(
      find.text(cardName(store.readings.single.cards.single)),
      findsOneWidget,
    );
    expect(
      find.text(tr(store.readings.single.cards.single.meaning)),
      findsOneWidget,
    );
    await goBack(tester);
    await tapText(tester, 'Магазин кристаллов');
    expect(find.text('История кристаллов'), findsOneWidget);
  });

  testWidgets('daily card is saved once and can be revisited', (tester) async {
    final store = await startApp(tester);
    await tapText(tester, 'Daily Card');
    await tapText(tester, 'Reveal card');
    final name = store.readings.single.cards.single.name;
    expect(find.text(name), findsOneWidget);
    await tapText(tester, 'View reading');
    expect(find.text(name), findsOneWidget);
    await goBack(tester);
    await tapText(tester, 'Daily Card');
    expect(find.text(name), findsOneWidget);
    expect(store.readings, hasLength(1));
    final restored = ReadingStore(await SharedPreferences.getInstance())
      ..restore();
    expect(restored.dailyFor(DateTime.now())?.cards.single.name, name);
  });

  testWidgets('first personal daily draw keeps older Death in history', (
    tester,
  ) async {
    final store = await startApp(
      tester,
      history: [
        jsonEncode({
          'spread': 'daily',
          'createdAt': DateTime.now().toIso8601String(),
          'cards': ['m-13'],
        }),
      ],
    );
    expect(store.readings.single.cards.single.name, 'Death');
    expect(store.dailyFor(DateTime.now()), isNull);

    await tapText(tester, 'Daily Card');
    await tapText(tester, 'Reveal card');
    final daily = store.dailyFor(DateTime.now())!;
    expect(daily.cards.single.id, isNot('m-13'));
    expect(store.readings.last.cards.single.id, 'm-13');
    expect(store.readings, hasLength(2));

    await tapText(tester, 'View reading');
    await goBack(tester);
    await tapText(tester, 'Daily Card');
    expect(find.text(daily.cards.single.name), findsOneWidget);
    expect(store.readings, hasLength(2));
  });

  for (final spread in Spread.values.where(
    (spread) => spread != Spread.daily,
  )) {
    final count = spread.positions.length;

    test('$count-card spreads can sample all 78 cards without repeats', () {
      final random = Random(42);
      final drawn = <TarotCard>{};

      for (var i = 0; i < 300; i++) {
        final cards = drawSpread(spread, random);
        expect(cards, hasLength(count));
        expect(cards.toSet(), hasLength(count));
        drawn.addAll(cards);
      }

      expect(drawn, unorderedEquals(deck));
    });

    testWidgets('$count-card spread reveals, stores and opens each position', (
      tester,
    ) async {
      final store = await startApp(tester, width: 320);
      await store.addDemoCrystals(100);
      await tapText(tester, 'Tarot\nSpreads');
      await tapText(tester, '$count');
      await tapText(tester, 'Start reading');
      await tapText(tester, 'Shuffle deck');
      await tapText(tester, 'Reveal card');
      for (var i = 1; i < count; i++) {
        await tapText(tester, 'Reveal next card');
      }

      final reading = store.readings.single;
      expect(reading.spread, spread);
      expect(reading.cards.toSet(), hasLength(count));
      await tapText(tester, 'View reading');
      expect(find.text('Your spread'), findsOneWidget);

      for (var i = 1; i < count; i++) {
        final card = reading.cards[i];
        final thumbnail = find.byWidgetPredicate(
          (widget) => widget is CardArtwork && widget.card == card,
        );
        await tester.ensureVisible(thumbnail);
        await tester.tap(thumbnail);
        await tester.pumpAndSettle();
        expect(find.text(card.name), findsOneWidget);
        expect(find.text(spread.positions[i].toUpperCase()), findsOneWidget);
      }

      await goBack(tester);
      await goBack(tester);
      await tapText(tester, 'Reading\nHistory');
      expect(find.text(spread.title), findsOneWidget);
      await tapText(tester, 'Daily');
      expect(find.text('No readings for this spread'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
