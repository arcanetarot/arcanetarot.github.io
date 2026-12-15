import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'deck.dart';

class Reading {
  Reading(
    this.spread,
    this.createdAt,
    List<TarotCard> cards, {
    this.personalDaily = false,
  }) : cards = List.unmodifiable(cards);

  final Spread spread;
  final DateTime createdAt;
  final List<TarotCard> cards;
  final bool personalDaily;

  Map<String, Object> toJson() => {
    'spread': spread.name,
    'createdAt': createdAt.toIso8601String(),
    'cards': cards.map((card) => card.id).toList(),
    if (personalDaily) 'personalDaily': true,
  };

  static Reading? decode(String serialized) {
    try {
      final data = jsonDecode(serialized) as Map<String, dynamic>;
      final spread = Spread.values.byName(data['spread'] as String);
      final createdAt = DateTime.parse(data['createdAt'] as String);
      final ids = (data['cards'] as List).cast<String>();
      final cards = ids
          .map((id) => cardsById[id])
          .whereType<TarotCard>()
          .toList();
      if (cards.length == spread.positions.length &&
          ids.toSet().length == cards.length) {
        return Reading(
          spread,
          createdAt,
          cards,
          personalDaily: data['personalDaily'] == true,
        );
      }
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    } on TypeError {
      return null;
    }
    return null;
  }
}

class ReadingStore extends ChangeNotifier {
  ReadingStore(this._preferences);

  static const _historyKey = 'readings.v1';
  static const _welcomeKey = 'entered.v1';

  final SharedPreferences _preferences;
  final List<Reading> _readings = [];
  bool _entered = false;

  List<Reading> get readings => List.unmodifiable(_readings);
  bool get entered => _entered;

  void restore() {
    _entered = _preferences.getBool(_welcomeKey) ?? false;
    _readings
      ..clear()
      ..addAll(
        (_preferences.getStringList(_historyKey) ?? const [])
            .map(Reading.decode)
            .whereType<Reading>(),
      )
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Iterable<Reading> _dailyReadingsOn(DateTime date) {
    final day = localDateKey(date);
    return _readings.where(
      (reading) =>
          reading.spread == Spread.daily &&
          localDateKey(reading.createdAt) == day,
    );
  }

  Reading? dailyFor(DateTime date) =>
      _dailyReadingsOn(date)
          .where((reading) => reading.personalDaily)
          .firstOrNull;

  Reading pickDaily(DateTime date, Random random) {
    final saved = dailyFor(date);
    if (saved != null) return saved;

    // An old calendar-based draw stays in history. Give the first personal
    // draw a different card if the old draw is from the same local day.
    final previous = _dailyReadingsOn(date).firstOrNull?.cards.single;
    final candidates = previous == null
        ? deck
        : deck.where((card) => card.id != previous.id).toList();
    final card = candidates[random.nextInt(candidates.length)];
    return Reading(Spread.daily, date, [card], personalDaily: true);
  }

  Future<void> enter() async {
    _entered = true;
    notifyListeners();
    await _preferences.setBool(_welcomeKey, true);
  }

  Future<void> save(Reading reading) async {
    if (reading.spread == Spread.daily && dailyFor(reading.createdAt) != null) {
      return;
    }
    _readings.insert(0, reading);
    notifyListeners();
    await _preferences.setStringList(
      _historyKey,
      _readings.map((entry) => jsonEncode(entry.toJson())).toList(),
    );
  }
}
