import 'dart:math';

enum Suit {
  major('Major Arcana', 'm'),
  wands('Wands', 'w'),
  cups('Cups', 'c'),
  swords('Swords', 's'),
  pentacles('Pentacles', 'p');

  const Suit(this.label, this.prefix);

  final String label;
  final String prefix;
}

class TarotCard {
  const TarotCard(this.id, this.name, this.suit, this.theme, this.meaning);

  final String id;
  final String name;
  final Suit suit;
  final String theme;
  final String meaning;

  String get image => 'assets/cards/$id.webp';
}

enum Spread {
  daily('Daily Card', ['Focus']),
  three('Three cards', ['Past', 'Present', 'Future']),
  five('Five cards', [
    'Situation',
    'Challenge',
    'Resource',
    'Advice',
    'Next step',
  ]),
  seven('Seven cards', [
    'Situation',
    'Root',
    'Past',
    'Present',
    'Hidden influence',
    'Advice',
    'Direction',
  ]),
  nine('Nine cards', [
    'Past · Mind',
    'Past · Heart',
    'Past · Action',
    'Present · Mind',
    'Present · Heart',
    'Present · Action',
    'Future · Mind',
    'Future · Heart',
    'Future · Action',
  ]);

  const Spread(this.title, this.positions);

  final String title;
  final List<String> positions;
}

String localDateKey(DateTime date) => [
  date.year.toString().padLeft(4, '0'),
  date.month.toString().padLeft(2, '0'),
  date.day.toString().padLeft(2, '0'),
].join('-');

TarotCard cardForDay(DateTime date) {
  final day = int.parse(localDateKey(date).replaceAll('-', ''));
  return deck[Random(day).nextInt(deck.length)];
}

List<TarotCard> drawSpread(Spread spread, Random random) {
  final shuffled = List<TarotCard>.of(deck)..shuffle(random);
  return shuffled.take(spread.positions.length).toList(growable: false);
}

typedef _Meaning = (String, String);
typedef _Major = (String, String, String);

const _major = <_Major>[
  (
    'The Fool',
    'Beginnings · trust',
    'A new direction asks for curiosity and a little courage. Take one honest first step and give yourself room to learn as you go.',
  ),
  (
    'The Magician',
    'Initiative · skill',
    'The tools you need are already within reach. Choose one clear intention and put what you know into practice.',
  ),
  (
    'The High Priestess',
    'Intuition · stillness',
    'Some answers arrive when you give them silence. Notice what you keep sensing beneath the noise before you make a decision.',
  ),
  (
    'The Empress',
    'Care · creation',
    'Growth follows attention. Feed an idea, a relationship, or your body with the steady care you would give a garden.',
  ),
  (
    'The Emperor',
    'Structure · responsibility',
    'A clear boundary can make room for trust. Decide which responsibilities are yours and what structure would help you carry them well.',
  ),
  (
    'The Hierophant',
    'Tradition · learning',
    'A practice passed down by others may have something to teach you. Ask which parts of it you want to make your own.',
  ),
  (
    'The Lovers',
    'Choice · alignment',
    'This choice touches what you value. Pay attention to the commitments that allow you to be honest with yourself and with others.',
  ),
  (
    'The Chariot',
    'Direction · resolve',
    'Pulling in two directions takes energy. Pick a destination and bring your competing impulses into service of it.',
  ),
  (
    'Strength',
    'Patience · courage',
    'Quiet courage has room for difficult feelings. Meet the part of yourself that wants to react with patience and a firm, gentle hand.',
  ),
  (
    'The Hermit',
    'Solitude · insight',
    'Make space away from the usual advice. A small period of solitude may help you hear the question you actually want to answer.',
  ),
  (
    'Wheel of Fortune',
    'Cycles · change',
    'The situation is moving. Notice what you can influence now and adjust your plans as the rest of the picture shifts.',
  ),
  (
    'Justice',
    'Fairness · accountability',
    'Weigh the facts and the consequences of your actions. Consider what you would call fair if you stood on the other side.',
  ),
  (
    'The Hanged Man',
    'Pause · perspective',
    'A deliberate pause can change what you see. Set down the urgency long enough to look at the matter from another angle.',
  ),
  (
    'Death',
    'Closure · renewal',
    'An ending can free energy for a change already underway. Name what has run its course and give it a proper farewell.',
  ),
  (
    'Temperance',
    'Balance · integration',
    'Blend two approaches gradually. The combination that works may take a few small adjustments to find.',
  ),
  (
    'The Devil',
    'Attachment · agency',
    'Look closely at a pattern that feels hard to leave. Naming what it offers and what it costs can give you back a choice.',
  ),
  (
    'The Tower',
    'Upheaval · clarity',
    'When an assumption breaks, notice what the disruption reveals. Start rebuilding from the parts you can still rely on.',
  ),
  (
    'The Star',
    'Hope · renewal',
    'Give yourself time to recover and reconnect with a goal that still feels true. A gentle, repeatable action can renew your confidence.',
  ),
  (
    'The Moon',
    'Uncertainty · dreams',
    'Feelings and facts can be hard to tell apart in low light. Stay curious, keep track of what you know, and let the uncertainty settle.',
  ),
  (
    'The Sun',
    'Joy · clarity',
    'Let yourself enjoy what is going well. Simple candor and shared enthusiasm can make a good moment more sustaining.',
  ),
  (
    'Judgement',
    'Reflection · awakening',
    'Look back long enough to see what you have learned. Then choose the part of your life that you are ready to answer for and renew.',
  ),
  (
    'The World',
    'Completion · belonging',
    'A cycle is coming together. Mark what you have finished and notice which experiences you want to carry into what comes next.',
  ),
];

const _ranks = [
  ('ace', 'Ace'),
  ('2', 'Two'),
  ('3', 'Three'),
  ('4', 'Four'),
  ('5', 'Five'),
  ('6', 'Six'),
  ('7', 'Seven'),
  ('8', 'Eight'),
  ('9', 'Nine'),
  ('10', 'Ten'),
  ('page', 'Page'),
  ('knight', 'Knight'),
  ('queen', 'Queen'),
  ('king', 'King'),
];

const _minor = <Suit, List<_Meaning>>{
  Suit.wands: [
    (
      'Spark · potential',
      'An idea has energy behind it. Try a small experiment while your curiosity is fresh.',
    ),
    (
      'Planning · horizons',
      'You have a foothold and a wider view. Compare your options and decide which direction deserves your effort.',
    ),
    (
      'Expansion · foresight',
      'Something you set in motion is reaching beyond your immediate view. Make room for the opportunities it brings back.',
    ),
    (
      'Celebration · community',
      'A milestone is worth sharing. Welcome the people who helped you reach it and enjoy a moment of stability.',
    ),
    (
      'Friction · practice',
      'Several impulses are competing for space. Let the differences sharpen your thinking and agree on a way to work together.',
    ),
    (
      'Recognition · confidence',
      'A visible success can bring others with you. Accept the recognition and remember who encouraged your progress.',
    ),
    (
      'Conviction · boundaries',
      'Protect a position you have worked for. Choose carefully which demands actually need an answer.',
    ),
    (
      'Momentum · messages',
      'Things are moving quickly enough that timing matters. Respond while the direction is clear and simplify the next handoff.',
    ),
    (
      'Resilience · limits',
      'You have come far and may be tired. Guard your remaining energy and ask for support where you can.',
    ),
    (
      'Burden · delegation',
      'The load has become bigger than the task. Put down an obligation you no longer need to carry alone.',
    ),
    (
      'Curiosity · adventure',
      'Follow a creative impulse far enough to learn what excites you. Give this early idea room to be playful.',
    ),
    (
      'Boldness · momentum',
      'Your enthusiasm can open a door. Take a purposeful step and check that you can sustain the pace.',
    ),
    (
      'Charisma · warmth',
      'Make your enthusiasm visible and welcome the energy of others. Generosity and confidence can coexist.',
    ),
    (
      'Vision · leadership',
      'Give a promising idea a clear direction. Your example will matter as much as your instructions.',
    ),
  ],
  Suit.cups: [
    (
      'Openness · feeling',
      'A feeling is asking to be welcomed. Give it a small, tangible place in your day.',
    ),
    (
      'Reciprocity · connection',
      'Look for a meeting where both sides are willing to listen. Give and receive with equal honesty.',
    ),
    (
      'Friendship · celebration',
      'Shared joy renews a sense of belonging. Find a way to celebrate with someone who understands the moment.',
    ),
    (
      'Withdrawal · attention',
      'You may need time to understand your lack of interest. See whether a quiet opportunity has been waiting nearby.',
    ),
    (
      'Loss · adjustment',
      'Make room for disappointment. When you are ready, notice the pieces that are still available to you.',
    ),
    (
      'Memory · kindness',
      'An old memory may return with something gentle to offer. Keep the lesson that helps you live more fully now.',
    ),
    (
      'Possibilities · discernment',
      'Several options are tempting in the abstract. Pick one and ask what it would require in an ordinary day.',
    ),
    (
      'Leaving · purpose',
      'Something familiar has stopped giving you what you need. Make space to walk toward what matters more now.',
    ),
    (
      'Satisfaction · gratitude',
      'Pause to name a wish that has already been met. Let yourself appreciate the details of having it.',
    ),
    (
      'Harmony · belonging',
      'Think about the ordinary habits that make you feel at home with others. Invest in one today.',
    ),
    (
      'Imagination · receptivity',
      'An unexpected feeling or message may start a creative thought. Listen with the curiosity you would give a stranger’s story.',
    ),
    (
      'Invitation · idealism',
      'An invitation can express something hard to say directly. Match your gesture to what you can honestly offer.',
    ),
    (
      'Empathy · inner life',
      'Listen closely to what someone is feeling, including yourself. Keep enough space to distinguish their experience from yours.',
    ),
    (
      'Composure · compassion',
      'Let the feeling be real and choose how to act on it. Steadiness can make compassion easier to receive.',
    ),
  ],
  Suit.swords: [
    (
      'Clarity · truth',
      'Find the sentence that makes the situation clearer. Use it to separate a useful decision from the surrounding noise.',
    ),
    (
      'Stalemate · choice',
      'You may be holding two options in balance. Identify the missing piece of information and decide when it is time to choose.',
    ),
    (
      'Grief · honesty',
      'A painful truth deserves a little care. Give yourself time to feel it and speak about it when you are ready.',
    ),
    (
      'Rest · recovery',
      'Set the immediate question aside for a short while. Rest can restore the attention you need to handle it well.',
    ),
    (
      'Conflict · consequences',
      'Ask what winning would cost and whom it would affect. A quieter resolution may be available to you.',
    ),
    (
      'Transition · passage',
      'Change can carry sadness and relief together. Bring with you what will support you beyond this difficult stretch.',
    ),
    (
      'Strategy · discretion',
      'Consider what you are keeping to yourself and why. An intentional plan is easier to live with when its purpose is clear.',
    ),
    (
      'Constraint · perspective',
      'List the limits you can verify. A small action may be possible inside one of the spaces you had treated as closed.',
    ),
    (
      'Worry · perspective',
      'A worry can feel larger when it stays unspoken. Write it down or share it with someone who can help you see it more clearly.',
    ),
    (
      'Ending · recovery',
      'Something demanding has reached its limit. Give yourself the immediate care you need before working out what comes next.',
    ),
    (
      'Questions · alertness',
      'A good question can untangle a complicated situation. Check what you have heard and keep your mind open to the answer.',
    ),
    (
      'Resolve · urgency',
      'Direct energy can help you move through resistance. Set a clear aim so speed serves the decision you actually want to make.',
    ),
    (
      'Discernment · candor',
      'State what you see with clarity and humility. A fair boundary can protect both your attention and the relationship.',
    ),
    (
      'Reason · judgment',
      'Explain your reasoning and review the evidence. A clear decision is easier for others to understand and for you to revisit.',
    ),
  ],
  Suit.pentacles: [
    (
      'Opportunity · foundations',
      'A practical opening deserves a practical first step. Put time or attention into something that can grow.',
    ),
    (
      'Flexibility · priorities',
      'Several commitments need your attention. Adjust the rhythm and decide which one needs your focus today.',
    ),
    (
      'Craft · collaboration',
      'Build something with people who bring different skills. Ask for clear feedback while the work is still easy to shape.',
    ),
    (
      'Security · control',
      'Consider which resources make you feel secure and where holding too tightly costs you flexibility.',
    ),
    (
      'Hardship · support',
      'A shortage can make it hard to see the help nearby. Take one concrete step toward a resource or a trusted person.',
    ),
    (
      'Generosity · exchange',
      'Pay attention to how support moves between people. Give what you can afford and receive assistance without diminishing yourself.',
    ),
    (
      'Patience · assessment',
      'Check what your effort has produced so far. Decide where to be patient and where your work would benefit from a change.',
    ),
    (
      'Practice · diligence',
      'Skill grows through careful repetition. Select one small part of the work and give it your full attention.',
    ),
    (
      'Independence · abundance',
      'Enjoy a result that your patience helped create. Notice the choices that gave you this kind of freedom.',
    ),
    (
      'Legacy · stability',
      'Consider who benefits from what you are building over time. Strengthen a routine or resource that others can share.',
    ),
    (
      'Study · opportunity',
      'An idea can become a skill with practice. Give the first lesson a time and a place.',
    ),
    (
      'Reliability · progress',
      'Pick an achievable task and finish it thoroughly. A steady rhythm can carry you farther than a sudden burst.',
    ),
    (
      'Care · resourcefulness',
      'Tend to the practical conditions that allow you and others to thrive. A simple act of care can make the day easier.',
    ),
    (
      'Stewardship · stability',
      'Use your resources with an eye to lasting value. Make one decision that respects both your ambition and your responsibilities.',
    ),
  ],
};

final deck = List<TarotCard>.unmodifiable([
  for (final (index, (name, theme, meaning)) in _major.indexed)
    TarotCard(
      'm-${index.toString().padLeft(2, '0')}',
      name,
      Suit.major,
      theme,
      meaning,
    ),
  for (final MapEntry(key: suit, value: meanings) in _minor.entries)
    for (final (index, (rank, name)) in _ranks.indexed)
      TarotCard(
        '${suit.prefix}-$rank',
        '$name of ${suit.label}',
        suit,
        meanings[index].$1,
        meanings[index].$2,
      ),
]);

final cardsById = {for (final card in deck) card.id: card};
