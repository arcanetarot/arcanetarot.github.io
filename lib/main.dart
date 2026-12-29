import 'src/localization.dart';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/arcane_style.dart';
import 'src/deck.dart';
import 'src/reading_store.dart';
import 'src/readings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = ReadingStore(await SharedPreferences.getInstance())..restore();
  runApp(NeonArcaneApp(store: store));
}

class NeonArcaneApp extends StatefulWidget {
  const NeonArcaneApp({super.key, required this.store});

  final ReadingStore store;

  @override
  State<NeonArcaneApp> createState() => _NeonArcaneAppState();
}

class _NeonArcaneAppState extends State<NeonArcaneApp>
    with WidgetsBindingObserver {
  ReadingStore get store => widget.store;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    if (store.language == null && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      russian =
          (store.language ??
              WidgetsBinding.instance.platformDispatcher.locale.languageCode) ==
          'ru';
      return MaterialApp(
        key: ValueKey(russian),
        locale: Locale(russian ? 'ru' : 'en'),
        supportedLocales: const [Locale('en'), Locale('ru')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        title: 'Neon Arcane Tarot',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          colorScheme: const ColorScheme.dark(
            primary: violet,
            onPrimary: ink,
            surface: panel,
            onSurface: pale,
          ),
          fontFamily: 'Cormorant',
          scaffoldBackgroundColor: ink,
          snackBarTheme: const SnackBarThemeData(
            backgroundColor: panel,
            contentTextStyle: TextStyle(
              color: pale,
              fontFamily: 'Cormorant',
              fontSize: 18,
            ),
          ),
        ),
        home: ListenableBuilder(
          listenable: store,
          builder: (context, child) => store.entered
              ? _Home(store: store)
              : _Welcome(onEnter: store.enter, store: store),
        ),
      );
    },
  );
}

class _Brand extends StatelessWidget {
  const _Brand({this.stacked = false});

  final bool stacked;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    label: 'Neon Arcane Tarot',
    excludeSemantics: true,
    child: Column(
      children: [
        Text(
          stacked ? 'NEON\nARCANE' : 'NEON ARCANE',
          textAlign: TextAlign.center,
          style: serif(
            stacked ? 68 : 46,
            spacing: stacked ? 2 : 1.2,
            height: stacked ? .88 : 1,
            weight: 320,
            glow: true,
          ),
        ),
        SizedBox(height: stacked ? 14 : 10),
        Text('T A R O T', style: smallCaps(color: const Color(0xffedb6f6))),
      ],
    ),
  );
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.onEnter, required this.store});

  final Future<void> Function() onEnter;
  final ReadingStore store;

  @override
  Widget build(BuildContext context) => ArcaneScaffold(
    child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Column(
        children: [
          const SizedBox(height: 12),
          _LanguagePicker(store: store),
          const SizedBox(height: 36),
          const ArcaneSigil(size: 102, opacity: .75),
          const SizedBox(height: 20),
          Text(tr('Welcome to'), style: serif(23, italic: true, color: muted)),
          const SizedBox(height: 15),
          const _Brand(stacked: true),
          const SizedBox(height: 23),
          const ArcaneDivider(width: 197),
          const SizedBox(height: 15),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 318),
            child: Text(
              tr(
                'Step into the world of neon-lit wisdom. Draw a daily card or explore a Tarot spread.',
              ),
              style: serif(23, italic: true, height: 1.22),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 30),
          const SizedBox(height: 26),
          ArcaneButton(
            label: tr('Enter the world of wisdom'),
            onPressed: () async {
              try {
                await onEnter();
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        tr('Could not save your welcome preference.'),
                      ),
                    ),
                  );
                }
              }
            },
          ),
          const SizedBox(height: 62),
        ],
      ),
    ),
  );
}

class _Home extends StatelessWidget {
  const _Home({required this.store});

  final ReadingStore store;

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  void _openDaily(BuildContext context) {
    store.claimDailyBonus(DateTime.now());
    final reading = store.dailyFor(DateTime.now());
    _open(
      context,
      reading == null
          ? DrawScreen(spread: Spread.daily, store: store)
          : ReadingResult(reading: reading, store: store),
    );
  }

  @override
  Widget build(BuildContext context) => ArcaneScaffold(
    child: LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 13),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              _LanguagePicker(store: store),
              const SizedBox(height: 21),
              const _Brand(),
              const SizedBox(height: 17),
              const ArcaneDivider(),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, bounds) {
                  final size = bounds.maxWidth.clamp(0.0, 363.0);
                  final large = size * .76;
                  final small = size * .43;
                  final dailyOpened = store.dailyFor(DateTime.now()) != null;
                  return SizedBox(
                    width: size,
                    height: size * 1.10,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        Positioned(
                          top: size * .13,
                          child: ArcaneSigil(size: size * .89, opacity: .28),
                        ),
                        Positioned(
                          top: 1,
                          child: DiamondTile(
                            size: large,
                            title: tr('Daily Card'),
                            subtitle: dailyOpened
                                ? tr('Revisit your card')
                                : tr('Reveal your card\nof the day'),
                            icon: Icons.auto_awesome,
                            large: true,
                            onPressed: () => _openDaily(context),
                          ),
                        ),
                        Positioned(
                          top: size * .663,
                          left: size * .033,
                          child: DiamondTile(
                            size: small,
                            title: tr('Tarot\nSpreads'),
                            icon: Icons.style_outlined,
                            onPressed: () =>
                                _open(context, SpreadScreen(store: store)),
                          ),
                        ),
                        Positioned(
                          top: size * .663,
                          right: size * .033,
                          child: DiamondTile(
                            size: small,
                            title: tr('Reading\nHistory'),
                            icon: Icons.history_rounded,
                            onPressed: () =>
                                _open(context, HistoryScreen(store: store)),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              ListenableBuilder(
                listenable: store,
                builder: (context, _) => Text(
                  russian
                      ? '✦ ${store.balance} тестовых кристаллов'
                      : '✦ ${store.balance} test crystals',
                  style: serif(23, color: violet),
                ),
              ),
              TextButton.icon(
                onPressed: () => _open(context, _Shop(store: store)),
                icon: const Icon(Icons.diamond_outlined),
                label: Text(tr('Crystal shop'), style: serif(21)),
              ),
              const SizedBox(height: 18),
              const ArcaneDivider(width: 118),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Shop extends StatelessWidget {
  const _Shop({required this.store});
  final ReadingStore store;
  @override
  Widget build(BuildContext context) => ArcaneScaffold(
    back: true,
    heading: tr('Crystal shop'),
    child: ListenableBuilder(
      listenable: store,
      builder: (context, _) => SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              russian
                  ? 'Тестовый баланс: ${store.balance} кристаллов'
                  : 'Test balance: ${store.balance} crystals',
              style: serif(25),
            ),
            const SizedBox(height: 10),
            Text(
              tr(
                'Prototype only. No payment is collected. Package prices are proposed.',
              ),
              textAlign: TextAlign.center,
              style: serif(19, color: muted),
            ),
            for (final pack in [
              (100, r'$2.99'),
              (300, r'$6.99'),
              (800, r'$14.99'),
            ])
              ListTile(
                title: Text(
                  russian ? '${pack.$1} кристаллов' : '${pack.$1} crystals',
                  style: serif(23),
                ),
                subtitle: Text(
                  russian
                      ? 'Пример цены ${pack.$2}'
                      : 'Example price ${pack.$2}',
                ),
                trailing: TextButton(
                  onPressed: () => store.addDemoCrystals(pack.$1),
                  child: Text(russian ? 'Добавить' : 'Add'),
                ),
              ),
            const ArcaneDivider(),
            const SizedBox(height: 16),
            Text(tr('Crystal activity'), style: serif(25)),
            for (final entry in store.transactions)
              ListTile(dense: true, title: Text(transactionText(entry))),
          ],
        ),
      ),
    ),
  );
}

class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker({required this.store});
  final ReadingStore store;
  @override
  Widget build(BuildContext context) => DropdownButton<String>(
    value: store.language ?? 'auto',
    underline: const SizedBox.shrink(),
    icon: const Icon(Icons.language),
    items: [
      DropdownMenuItem(
        value: 'auto',
        child: Text(russian ? 'Язык устройства' : 'Device language'),
      ),
      const DropdownMenuItem(value: 'en', child: Text('English')),
      const DropdownMenuItem(value: 'ru', child: Text('Русский')),
    ],
    onChanged: (value) => store.setLanguage(value == 'auto' ? null : value),
  );
}
