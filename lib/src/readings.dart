import 'localization.dart';

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'arcane_style.dart';
import 'deck.dart';
import 'reading_store.dart';

const spreadPrices = {
  Spread.three: 30,
  Spread.five: 50,
  Spread.seven: 70,
  Spread.nine: 100,
};

const _spreadDetails = <Spread, String>{
  Spread.three: 'Past, present and future',
  Spread.five: 'Understand a situation',
  Spread.seven: 'Explore what shapes you',
  Spread.nine: 'Mind, heart and action',
};

class SpreadScreen extends StatelessWidget {
  const SpreadScreen({super.key, required this.store});

  final ReadingStore store;

  @override
  Widget build(BuildContext context) => ArcaneScaffold(
    back: true,
    heading: tr('Tarot Spreads'),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 65),
      child: Column(
        children: [
          Text(tr('Choose a spread'), style: smallCaps()),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.maxWidth.clamp(0.0, 375.0);
              final tile = size * .48;
              final shift = size * .31;
              final entries = _spreadDetails.entries.toList();
              DiamondTile option(int index) {
                final spread = entries[index].key;
                return DiamondTile(
                  size: tile,
                  number: spread.positions.length,
                  title: tr('Cards'),
                  subtitle: russian
                      ? '${spreadPrices[spread]} кристаллов'
                      : '${spreadPrices[spread]} crystals',
                  onPressed: () async {
                    final price = spreadPrices[spread]!;
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(
                          '${tr(spread.title)} · $price ${russian ? 'кристаллов' : 'crystals'}',
                        ),
                        content: Text(
                          russian
                              ? 'Баланс: ${store.balance} кристаллов. Расклад будет сразу сохранён.'
                              : 'Your balance: ${store.balance} crystals. The reading will be saved immediately.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: Text(tr('Cancel')),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: Text(tr('Start reading')),
                          ),
                        ],
                      ),
                    );
                    if (confirmed != true || !context.mounted) return;
                    if (store.balance < price) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            tr('Not enough test crystals. Visit the shop.'),
                          ),
                        ),
                      );
                      return;
                    }
                    final reading = Reading(
                      spread,
                      DateTime.now(),
                      drawSpread(spread, math.Random()),
                    );
                    await store.spend(price, spread.title);
                    await store.save(reading);
                    if (context.mounted) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => DrawScreen(
                            spread: spread,
                            store: store,
                            prepaid: reading,
                          ),
                        ),
                      );
                    }
                  },
                );
              }

              return SizedBox(
                width: size,
                height: tile + shift * 2,
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Positioned(
                      top: size * .08,
                      child: ArcaneSigil(size: size * .91, opacity: .42),
                    ),
                    Positioned(top: 0, child: option(0)),
                    Positioned(top: shift, left: 0, child: option(1)),
                    Positioned(top: shift, right: 0, child: option(2)),
                    Positioned(top: shift * 2, child: option(3)),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          const ArcaneDivider(width: 148),
          const SizedBox(height: 20),
          ArcaneButton(
            label: tr('Personal question · free preview'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PersonalReadingScreen(store: store),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            tr(
              'An automatic three-card reflection, saved only on this device.',
            ),
            textAlign: TextAlign.center,
            style: serif(18, color: muted),
          ),
        ],
      ),
    ),
  );
}

class PersonalReadingScreen extends StatefulWidget {
  const PersonalReadingScreen({super.key, required this.store});
  final ReadingStore store;
  @override
  State<PersonalReadingScreen> createState() => _PersonalReadingScreenState();
}

class _PersonalReadingScreenState extends State<PersonalReadingScreen> {
  final controller = TextEditingController();
  bool saving = false;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> start() async {
    final question = controller.text.trim();
    if (question.isEmpty || saving) return;
    setState(() => saving = true);
    final reading = Reading(
      Spread.three,
      DateTime.now(),
      drawSpread(Spread.three, math.Random()),
      question: question,
    );
    try {
      await widget.store.save(reading);
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => DrawScreen(
              spread: Spread.three,
              store: widget.store,
              prepaid: reading,
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr('Could not save your reading. Please try again.')),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => ArcaneScaffold(
    back: true,
    heading: tr('Personal question'),
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          Text(
            tr('What would you like to reflect on?'),
            style: serif(28, italic: true),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            tr(
              'Your question stays in this browser. This free preview is an automatic reading, with past, present and future positions.',
            ),
            style: serif(19, color: muted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          TextField(
            controller: controller,
            maxLength: 300,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: tr('Your question'),
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          ArcaneButton(
            label: tr('Create reading'),
            onPressed: controller.text.trim().isEmpty || saving ? null : start,
          ),
        ],
      ),
    ),
  );
}

class DrawScreen extends StatefulWidget {
  const DrawScreen({
    super.key,
    required this.spread,
    required this.store,
    this.prepaid,
  });

  final Spread spread;
  final ReadingStore store;
  final Reading? prepaid;

  @override
  State<DrawScreen> createState() => _DrawScreenState();
}

class _DrawScreenState extends State<DrawScreen> {
  final _random = math.Random();
  late List<TarotCard> _cards = _daily
      ? []
      : (widget.prepaid?.cards ?? drawSpread(widget.spread, _random));
  Reading? _completedReading;
  int _revealed = 0;
  int _shuffles = 0;

  bool get _daily => widget.spread == Spread.daily;
  bool get _complete => _revealed == widget.spread.positions.length;

  void _shuffle() {
    setState(() {
      if (!_daily && widget.prepaid == null) {
        _cards = drawSpread(widget.spread, _random);
      }
      _shuffles++;
    });
  }

  Future<void> _reveal() async {
    if (_complete) return;
    setState(() {
      if (_daily) {
        final reading = widget.store.pickDaily(DateTime.now(), _random);
        _cards = reading.cards;
        _completedReading = reading;
      }
      _revealed++;
      if (_complete && !_daily) {
        _completedReading =
            widget.prepaid ?? Reading(widget.spread, DateTime.now(), _cards);
      }
    });
    if (_complete) {
      try {
        if (widget.prepaid == null) await widget.store.save(_completedReading!);
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(tr('Could not save this reading to history.')),
            ),
          );
        }
      }
    }
  }

  void _viewReading() {
    final reading = _completedReading!;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ReadingResult(reading: reading, store: widget.store),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = _revealed > 0 ? _cards[_revealed - 1] : null;
    final daily = _daily;
    final hint = switch ((daily, _revealed, _complete)) {
      (true, 0, _) => tr('Take a breath, then tap or swipe the deck.'),
      (false, 0, _) => tr(_spreadDetails[widget.spread]!),
      (false, _, false) =>
        '${russian ? 'Следующая карта' : 'Next card'} · ${position(widget.spread.positions[_revealed])}',
      (_, _, _) => tr(current!.theme),
    };
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return ArcaneScaffold(
      back: true,
      heading: tr(widget.spread.title),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 7, 20, 44),
        child: Column(
          children: [
            Text(
              current == null
                  ? tr('THE DECK')
                  : (daily
                        ? tr('YOUR CARD')
                        : position(widget.spread.positions[_revealed - 1])
                              .toUpperCase()),
              style: smallCaps(color: violet),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 7),
            Text(
              (current == null ? null : cardName(current)) ??
                  (daily ? tr('Set your intention') : tr('Set your focus')),
              textAlign: TextAlign.center,
              style: serif(33, italic: true),
            ),
            const SizedBox(height: 17),
            Stack(
              alignment: Alignment.center,
              children: [
                const Positioned.fill(
                  child: IgnorePointer(
                    child: Center(child: ArcaneSigil(size: 302, opacity: .48)),
                  ),
                ),
                AnimatedSwitcher(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 340),
                  child: Padding(
                    key: ValueKey((current?.id, _shuffles)),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: current == null
                        ? GestureDetector(
                            onHorizontalDragEnd: (_) => _reveal(),
                            child: Semantics(
                              label: tr('Reveal card from the deck'),
                              button: true,
                              child: Material(
                                type: MaterialType.transparency,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(13),
                                  onTap: _reveal,
                                  child: SizedBox(
                                    width: 196,
                                    height: 309,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        for (var i = 3; i > 0; i--)
                                          Positioned(
                                            left: i * 3,
                                            right: 9 - i * 3,
                                            top: i * 3,
                                            bottom: 9 - i * 3,
                                            child: const CardBack(),
                                          ),
                                        Positioned(
                                          right: 9,
                                          bottom: 9,
                                          top: 0,
                                          left: 0,
                                          child: CardBack(
                                            active: _shuffles > 0,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          )
                        : Container(
                            width: 178,
                            height: 312,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: const Color(0xffecb0f7),
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: violet.withValues(alpha: .34),
                                  blurRadius: 28,
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: CardArtwork(card: current),
                          ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: serif(21, italic: true, color: muted),
            ),
            if (!daily) ...[
              const SizedBox(height: 8),
              Text(
                '$_revealed / ${_cards.length}',
                key: const Key('reveal-count'),
                style: smallCaps(color: violet),
              ),
            ],
            const SizedBox(height: 20),
            ArcaneButton(
              label: _complete
                  ? tr('View reading')
                  : (current == null
                        ? tr('Reveal card')
                        : tr('Reveal next card')),
              icon: _complete
                  ? Icons.arrow_forward_rounded
                  : Icons.auto_awesome,
              onPressed: _complete ? _viewReading : _reveal,
            ),
            if (_revealed == 0) ...[
              const SizedBox(height: 6),
              TextButton.icon(
                label: Text(
                  _shuffles == 0 ? tr('Shuffle deck') : tr('Shuffle again'),
                  style: serif(20, color: muted),
                ),
                icon: const Icon(Icons.shuffle_rounded, size: 17),
                onPressed: _shuffle,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum _Lens {
  love('Love', Icons.favorite_border_rounded),
  career('Career', Icons.work_outline_rounded),
  growth('Growth', Icons.spa_outlined);

  const _Lens(this.label, this.icon);

  final String label;
  final IconData icon;
}

const _questions = <Suit, List<String>>{
  Suit.major: [
    'Which pattern in a close relationship does this card bring into focus?',
    'What decision at work would benefit from this perspective?',
    'What is one small change you can make in response to this card?',
  ],
  Suit.wands: [
    'Where could you bring more initiative or playfulness to a relationship?',
    'Which project deserves your creative energy right now?',
    'What is a small experiment you would be willing to try?',
  ],
  Suit.cups: [
    'Which feeling would be worth expressing more openly?',
    'What kind of support would make your work feel more sustainable?',
    'Which feeling needs attention before you can choose a next step?',
  ],
  Suit.swords: [
    'Which conversation would benefit from a more direct question?',
    'Which assumption should you check before moving forward?',
    'What becomes clearer if you write out what you know?',
  ],
  Suit.pentacles: [
    'Which everyday act of care would make the most difference?',
    'What achievable task would make your situation more stable?',
    'Which habit could you practice long enough to see a change?',
  ],
};

String _topicReading(TarotCard card, _Lens lens) {
  final context = switch (lens) {
    _Lens.love => 'In relationships, consider how this theme shows up in the way you communicate your needs and listen to others. Look for a small, respectful action that supports a connection without assuming what another person feels.',
    _Lens.career => 'In work and finances, apply this theme to a choice you can influence. Separate what you know from what you still need to ask, then choose a practical next step that fits your resources.',
    _Lens.growth => 'For personal growth, notice when this theme appears in your habits or expectations. A small experiment can offer useful feedback without requiring an immediate answer or a dramatic change.',
  };
  return '${cardName(card)} · ${tr(card.theme)}\n\n${tr(card.meaning)}\n\n${tr(context)}\n\n${tr(_questions[card.suit]![lens.index])}';
}

class ReadingResult extends StatefulWidget {
  const ReadingResult({super.key, required this.reading, required this.store});

  final Reading reading;
  final ReadingStore store;

  @override
  State<ReadingResult> createState() => _ReadingResultState();
}

class _ReadingResultState extends State<ReadingResult> {
  int _index = 0;
  _Lens? _lens;

  void _selectCard(int index) {
    setState(() {
      _index = index;
      _lens = null;
    });
  }

  Future<void> _copyReading() async {
    final reading = widget.reading;
    final summary = [
      'Neon Arcane Tarot · ${tr(reading.spread.title)}',
      for (final (index, card) in reading.cards.indexed)
        '${position(reading.spread.positions[index])} — ${cardName(card)}\n${tr(card.meaning)}',
    ].join('\n\n');
    try {
      await Clipboard.setData(ClipboardData(text: summary));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('Reading copied to clipboard.'))),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr('Clipboard is unavailable in this browser.')),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reading = widget.reading;
    final card = reading.cards[_index];
    final multiple = reading.cards.length > 1;
    final resultTitle = reading.question != null
        ? tr('Personal reflection')
        : (multiple ? tr('Your spread') : tr(reading.spread.title));

    return ArcaneScaffold(
      back: true,
      heading: resultTitle,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 48),
        child: Column(
          children: [
            if (reading.question != null) ...[
              Text(tr('Your question'), style: smallCaps(color: violet)),
              const SizedBox(height: 6),
              Text(
                reading.question!,
                style: serif(22, italic: true),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                tr(
                  'A reflection prompted by your question, not an individually written answer.',
                ),
                style: serif(17, color: muted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
            ],
            if (multiple) ...[
              Text(
                tr('Select a card to read its meaning'),
                style: serif(20, color: muted, italic: true),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                alignment: WrapAlignment.center,
                children: [
                  for (final (index, candidate) in reading.cards.indexed)
                    Tooltip(
                      message:
                          '${position(reading.spread.positions[index])} · ${cardName(candidate)}',
                      child: Semantics(
                        selected: index == _index,
                        label:
                            '${position(reading.spread.positions[index])} · ${cardName(candidate)}',
                        child: InkWell(
                          onTap: () => _selectCard(index),
                          borderRadius: BorderRadius.circular(6),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            width: 44,
                            height: 69,
                            decoration: BoxDecoration(
                              color: panel,
                              border: Border.all(
                                color: index == _index ? pale : hairline,
                                width: index == _index ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: ExcludeSemantics(
                              child: CardArtwork(card: candidate),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: panel,
                border: Border.all(color: hairline),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: 292,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CardArtwork(
                          card: card,
                          alignment: const Alignment(0, -.35),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.transparent, panel],
                              begin: Alignment.center,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 9,
                          top: 9,
                          child: DiamondIcon(
                            icon: Icons.open_in_full,
                            label: tr('View full artwork'),
                            onPressed: () => showDialog<void>(
                              context: context,
                              builder: (_) => _ArtworkDialog(card: card),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 12,
                          left: 12,
                          right: 12,
                          child: Text(
                            multiple
                                ? position(reading.spread.positions[_index])
                                      .toUpperCase()
                                : tr(card.suit.label).toUpperCase(),
                            textAlign: TextAlign.center,
                            style: smallCaps(color: pale),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(19, 0, 19, 22),
                    child: Column(
                      children: [
                        Text(
                          cardName(card),
                          textAlign: TextAlign.center,
                          style: serif(38, italic: true),
                        ),
                        const SizedBox(height: 4),
                        const ArcaneDivider(width: 141),
                        const SizedBox(height: 4),
                        Text(
                          tr(card.theme),
                          style: serif(21, color: violet),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          tr(card.meaning),
                          style: serif(22, height: 1.26),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            if (!multiple)
              Wrap(
                spacing: 7,
                runSpacing: 7,
                alignment: WrapAlignment.center,
                children: [
                  for (final lens in _Lens.values)
                    ChoiceChip(
                      showCheckmark: false,
                      selected: _lens == lens,
                      selectedColor: const Color(0xff583164),
                      backgroundColor: panel,
                      side: const BorderSide(color: hairline),
                      avatar: Icon(lens.icon, size: 15, color: violet),
                      label: Text(
                        '${tr(lens.label)}${widget.store.isUnlocked(reading, lens.name) ? '' : ' · 3 ✦'}',
                        style: serif(19, weight: 650),
                      ),
                      onSelected: (value) async {
                        if (!value) {
                          setState(() => _lens = null);
                          return;
                        }
                        if (!widget.store.isUnlocked(reading, lens.name)) {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(
                                russian
                                    ? 'Открыть: ${tr(lens.label)} · 3 кристалла'
                                    : 'Unlock ${lens.label} · 3 crystals',
                              ),
                              content: Text(
                                tr(
                                  'Unlock a themed reflection for this card. It combines the card meaning with a topic prompt.',
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: Text(tr('Cancel')),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: Text(tr('Unlock')),
                                ),
                              ],
                            ),
                          );
                          if (confirmed != true || !context.mounted) return;
                          if (widget.store.balance < 3) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  tr(
                                    'Not enough test crystals. Visit the shop.',
                                  ),
                                ),
                              ),
                            );
                            return;
                          }
                          await widget.store.unlock(reading, lens.name);
                        }
                        if (mounted) setState(() => _lens = lens);
                      },
                    ),
                ],
              ),
            if (_lens case final lens?) ...[
              const SizedBox(height: 12),
              Text(
                _topicReading(card, lens),
                textAlign: TextAlign.center,
                style: serif(22, italic: true, color: muted),
              ),
            ],
            if (multiple) ...[
              const SizedBox(height: 6),
              Text(
                tr('Consider how the cards connect across their positions.'),
                style: serif(20, italic: true, color: muted),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: _copyReading,
              icon: const Icon(Icons.copy_rounded, size: 16),
              label: Text(tr('Copy reading'), style: serif(20, color: violet)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArtworkDialog extends StatelessWidget {
  const _ArtworkDialog({required this.card});

  final TarotCard card;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: ink,
    insetPadding: const EdgeInsets.all(16),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 5, 12, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  cardName(card),
                  textAlign: TextAlign.center,
                  style: serif(25, italic: true),
                ),
              ),
              IconButton(
                tooltip: tr('Close artwork'),
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          Flexible(
            child: CardArtwork(card: card, fit: BoxFit.contain),
          ),
        ],
      ),
    ),
  );
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.store});

  final ReadingStore store;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  Spread? _filter;

  @override
  Widget build(BuildContext context) => ArcaneScaffold(
    back: true,
    heading: tr('Reading History'),
    child: ListenableBuilder(
      listenable: widget.store,
      builder: (context, child) {
        final all = widget.store.readings;
        final readings = all
            .where((reading) => _filter == null || reading.spread == _filter)
            .toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 5, 20, 58),
          children: [
            if (all.isNotEmpty)
              Wrap(
                spacing: 6,
                runSpacing: 4,
                alignment: WrapAlignment.center,
                children: [
                  for (final spread in <Spread?>[null, ...Spread.values])
                    ChoiceChip(
                      showCheckmark: false,
                      selected: _filter == spread,
                      selectedColor: const Color(0xff583164),
                      side: const BorderSide(color: hairline),
                      label: Text(
                        spread == null
                            ? tr('All')
                            : (spread == Spread.daily
                                  ? tr('Daily')
                                  : russian
                                  ? '${spread.positions.length} карт'
                                  : '${spread.positions.length} cards'),
                        style: serif(17, weight: 650),
                      ),
                      onSelected: (value) =>
                          setState(() => _filter = value ? spread : null),
                    ),
                ],
              ),
            if (readings.isEmpty) ...[
              const SizedBox(height: 32),
              const Center(child: ArcaneSigil(size: 100, opacity: .57)),
              const SizedBox(height: 17),
              Text(
                all.isEmpty
                    ? tr('No readings yet')
                    : tr('No readings for this spread'),
                style: serif(27, italic: true),
                textAlign: TextAlign.center,
              ),
              if (all.isEmpty) ...[
                const SizedBox(height: 7),
                Text(
                  tr('Draw a card or complete a spread to start your history.'),
                  style: serif(21, color: muted),
                  textAlign: TextAlign.center,
                ),
              ],
            ] else ...[
              const SizedBox(height: 12),
              for (final reading in readings)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  color: panel,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: hairline),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: SizedBox(
                        width: 33,
                        height: 50,
                        child: ExcludeSemantics(
                          child: CardArtwork(card: reading.cards.first),
                        ),
                      ),
                    ),
                    title: Text(
                      reading.question == null
                          ? tr(reading.spread.title)
                          : tr('Personal reflection'),
                      style: serif(23, weight: 630),
                    ),
                    subtitle: Text(
                      reading.spread == Spread.daily
                          ? cardName(reading.cards.single)
                          : russian
                          ? '${reading.cards.length} карт'
                          : '${reading.cards.length} cards',
                      style: serif(18, color: muted),
                    ),
                    trailing: Text(
                      MaterialLocalizations.of(context)
                          .formatShortMonthDay(reading.createdAt),
                      style: serif(17, color: muted),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ReadingResult(
                          reading: reading,
                          store: widget.store,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    ),
  );
}
