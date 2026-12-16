/// Configuration complète d'une partie et préréglages de chaque mode.
library;

import 'cards.dart';

enum GameMode { classic, president, colors, extreme, turbo, duel, survival, teams, tournament, custom }

enum DrawRule { none, one, untilPlayable }

enum BotLevel { easy, normal, hard, expert }

enum ChaosEvent { storm, reversal, reshuffle, royalTax, revolution, doublePower, silence, rush, gift }

class RulesConfig {
  const RulesConfig({
    this.mode = GameMode.classic,
    this.seats = 4,
    this.handSize = 7,
    this.turnSeconds = 25,
    this.reactionSeconds = 5,
    this.rounds = 3,
    this.copies = 1,
    this.suits = Suit.values,
    this.values = const [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
    this.powers = fourEach,
    this.matchColor = true,
    this.matchHigher = true,
    this.matchEqual = false,
    this.maxCombo = 4,
    this.powersInCombos = false,
    this.passLocksOut = false,
    this.drawRule = DrawRule.one,
    this.drawAnytime = false,
    this.stackAttacks = false,
    this.attackCount = 3,
    this.stealCount = 1,
    this.lastCardRule = true,
    this.lastCardPenalty = 2,
    this.lastCardWindowMs = 3000,
    this.hierarchy = false,
    this.hierarchyPowers = false,
    this.survival = false,
    this.teams = false,
    this.events = const {},
    this.eventPercent = 0,
    this.maxRoundSeconds = 900,
    this.allowBots = true,
    this.botLevel = BotLevel.normal,
    this.spectators = true,
  });

  static const Map<Power, int> fourEach = {
    Power.attack: 4,
    Power.swap: 4,
    Power.reverse: 4,
    Power.block: 4,
    Power.domination: 4,
    Power.shield: 4,
    Power.chaos: 4,
    Power.steal: 4,
  };

  final GameMode mode;
  final int seats, handSize, turnSeconds, reactionSeconds, rounds, copies;
  final List<Suit> suits;
  final List<int> values;
  final Map<Power, int> powers;
  final bool matchColor, matchHigher, matchEqual;
  final int maxCombo;
  final bool powersInCombos, passLocksOut;
  final DrawRule drawRule;
  final bool drawAnytime, stackAttacks;
  final int attackCount, stealCount;
  final bool lastCardRule;
  final int lastCardPenalty, lastCardWindowMs;
  final bool hierarchy, hierarchyPowers, survival, teams;
  final Set<ChaosEvent> events;

  /// Probabilité (en %) qu'un événement se déclenche au début d'un tour.
  final int eventPercent;
  final int maxRoundSeconds;
  final bool allowBots;
  final BotLevel botLevel;
  final bool spectators;

  int get deckSize =>
      copies * suits.length * values.length + powers.values.fold(0, (a, b) => a + b);

  static RulesConfig preset(GameMode m, {int? seats, int? rounds, BotLevel? botLevel}) {
    final base = switch (m) {
      GameMode.classic => const RulesConfig(),
      GameMode.president => const RulesConfig(
        mode: GameMode.president,
        matchColor: false,
        passLocksOut: true,
        drawRule: DrawRule.none,
        hierarchy: true,
        handSize: 9,
        powers: {Power.domination: 2, Power.shield: 2, Power.block: 2, Power.reverse: 2},
      ),
      GameMode.colors => const RulesConfig(
        mode: GameMode.colors,
        matchHigher: false,
        matchEqual: true,
        maxCombo: 1,
      ),
      GameMode.extreme => const RulesConfig(
        mode: GameMode.extreme,
        powers: {
          Power.attack: 6,
          Power.swap: 5,
          Power.reverse: 5,
          Power.block: 5,
          Power.domination: 5,
          Power.shield: 6,
          Power.chaos: 4,
          Power.steal: 6,
        },
        attackCount: 4,
        stealCount: 2,
        stackAttacks: true,
        events: {...ChaosEvent.values},
        eventPercent: 9,
      ),
      GameMode.turbo => const RulesConfig(
        mode: GameMode.turbo,
        turnSeconds: 5,
        reactionSeconds: 3,
        maxRoundSeconds: 480,
      ),
      GameMode.duel => const RulesConfig(mode: GameMode.duel, seats: 2, rounds: 3),
      GameMode.survival => const RulesConfig(mode: GameMode.survival, survival: true, seats: 5),
      GameMode.teams => const RulesConfig(mode: GameMode.teams, teams: true, seats: 4),
      GameMode.tournament => const RulesConfig(mode: GameMode.tournament, rounds: 5),
      GameMode.custom => const RulesConfig(mode: GameMode.custom),
    };
    return base.copyWith(rounds: rounds, botLevel: botLevel).withSeats(seats ?? base.seats);
  }

  /// Change le nombre de places en réduisant la main si le paquet ne suffit plus.
  RulesConfig withSeats(int n) =>
      copyWith(seats: n, handSize: handSize.clamp(3, (deckSize - n) ~/ n < 3 ? 3 : (deckSize - n) ~/ n));

  /// Liste des incohérences (clés traduites côté interface). Vide = configuration valide.
  List<String> validate() {
    final e = <String>[];
    if (seats < 2 || seats > 8) e.add('seats');
    if (mode == GameMode.duel && seats != 2) e.add('duelSeats');
    if (teams && (seats < 4 || seats.isOdd)) e.add('teamSeats');
    if (survival && seats < 3) e.add('survivalSeats');
    if (handSize < 3 || handSize > 15) e.add('handSize');
    if (turnSeconds < 5 || turnSeconds > 120) e.add('turnSeconds');
    if (reactionSeconds < 2 || reactionSeconds > 15) e.add('reactionSeconds');
    if (rounds < 1 || rounds > 15) e.add('rounds');
    if (copies < 1 || copies > 3) e.add('copies');
    if (suits.isEmpty || suits.toSet().length != suits.length) e.add('suits');
    if (values.length < 4 ||
        values.toSet().length != values.length ||
        values.any((v) => v < 1 || v > 12)) {
      e.add('values');
    }
    if (powers.values.any((n) => n < 0 || n > 8)) e.add('powers');
    if (!matchColor && !matchHigher && !matchEqual) e.add('matching');
    if (maxCombo < 1 || maxCombo > 4) e.add('maxCombo');
    if (attackCount < 1 || attackCount > 6) e.add('attackCount');
    if (stealCount < 1 || stealCount > 3) e.add('stealCount');
    if (lastCardPenalty < 1 || lastCardPenalty > 5) e.add('lastCardPenalty');
    if (lastCardWindowMs < 1000 || lastCardWindowMs > 10000) e.add('lastCardWindow');
    if (eventPercent < 0 || eventPercent > 30) e.add('eventPercent');
    if (maxRoundSeconds < 120 || maxRoundSeconds > 3600) e.add('maxRoundSeconds');
    // Il doit rester au moins une carte par joueur dans la pioche après la distribution.
    if (seats * handSize + seats > deckSize) e.add('deckTooSmall');
    return e;
  }

  RulesConfig copyWith({
    GameMode? mode,
    int? seats,
    int? handSize,
    int? turnSeconds,
    int? reactionSeconds,
    int? rounds,
    int? copies,
    List<Suit>? suits,
    List<int>? values,
    Map<Power, int>? powers,
    bool? matchColor,
    bool? matchHigher,
    bool? matchEqual,
    int? maxCombo,
    bool? powersInCombos,
    bool? passLocksOut,
    DrawRule? drawRule,
    bool? drawAnytime,
    bool? stackAttacks,
    int? attackCount,
    int? stealCount,
    bool? lastCardRule,
    int? lastCardPenalty,
    bool? hierarchy,
    bool? hierarchyPowers,
    bool? survival,
    bool? teams,
    Set<ChaosEvent>? events,
    int? eventPercent,
    int? maxRoundSeconds,
    bool? allowBots,
    BotLevel? botLevel,
    bool? spectators,
  }) => RulesConfig(
    mode: mode ?? this.mode,
    seats: seats ?? this.seats,
    handSize: handSize ?? this.handSize,
    turnSeconds: turnSeconds ?? this.turnSeconds,
    reactionSeconds: reactionSeconds ?? this.reactionSeconds,
    rounds: rounds ?? this.rounds,
    copies: copies ?? this.copies,
    suits: suits ?? this.suits,
    values: values ?? this.values,
    powers: powers ?? this.powers,
    matchColor: matchColor ?? this.matchColor,
    matchHigher: matchHigher ?? this.matchHigher,
    matchEqual: matchEqual ?? this.matchEqual,
    maxCombo: maxCombo ?? this.maxCombo,
    powersInCombos: powersInCombos ?? this.powersInCombos,
    passLocksOut: passLocksOut ?? this.passLocksOut,
    drawRule: drawRule ?? this.drawRule,
    drawAnytime: drawAnytime ?? this.drawAnytime,
    stackAttacks: stackAttacks ?? this.stackAttacks,
    attackCount: attackCount ?? this.attackCount,
    stealCount: stealCount ?? this.stealCount,
    lastCardRule: lastCardRule ?? this.lastCardRule,
    lastCardPenalty: lastCardPenalty ?? this.lastCardPenalty,
    lastCardWindowMs: lastCardWindowMs,
    hierarchy: hierarchy ?? this.hierarchy,
    hierarchyPowers: hierarchyPowers ?? this.hierarchyPowers,
    survival: survival ?? this.survival,
    teams: teams ?? this.teams,
    events: events ?? this.events,
    eventPercent: eventPercent ?? this.eventPercent,
    maxRoundSeconds: maxRoundSeconds ?? this.maxRoundSeconds,
    allowBots: allowBots ?? this.allowBots,
    botLevel: botLevel ?? this.botLevel,
    spectators: spectators ?? this.spectators,
  );

  Map<String, dynamic> toJson() => {
    'mode': mode.name,
    'seats': seats,
    'hand': handSize,
    'turn': turnSeconds,
    'react': reactionSeconds,
    'rounds': rounds,
    'copies': copies,
    'suits': suits.map((s) => s.code).join(),
    'values': values.join(','),
    'powers': Power.values.map((p) => powers[p] ?? 0).join(','),
    'flags': [
      matchColor, matchHigher, matchEqual, powersInCombos, passLocksOut, drawAnytime, stackAttacks, //
      lastCardRule, hierarchy, hierarchyPowers, survival, teams, allowBots, spectators,
    ].map((b) => b ? '1' : '0').join(),
    'combo': maxCombo,
    'draw': drawRule.name,
    'atk': attackCount,
    'steal': stealCount,
    'pen': lastCardPenalty,
    'win': lastCardWindowMs,
    'events': events.map((e) => e.name).join(','),
    'evp': eventPercent,
    'max': maxRoundSeconds,
    'bot': botLevel.name,
  };

  factory RulesConfig.fromJson(Map<dynamic, dynamic> j) {
    final f = (j['flags'] as String).split('').map((c) => c == '1').toList();
    final pw = (j['powers'] as String).split(',').map(int.parse).toList();
    final ev = j['events'] as String? ?? '';
    return RulesConfig(
      mode: GameMode.values.byName(j['mode'] as String),
      seats: j['seats'] as int,
      handSize: j['hand'] as int,
      turnSeconds: j['turn'] as int,
      reactionSeconds: j['react'] as int,
      rounds: j['rounds'] as int,
      copies: j['copies'] as int,
      suits: [
        for (final c in (j['suits'] as String).split('')) Suit.values.firstWhere((s) => s.code == c),
      ],
      values: (j['values'] as String).split(',').map(int.parse).toList(),
      powers: {for (final p in Power.values) p: pw[p.index]},
      matchColor: f[0],
      matchHigher: f[1],
      matchEqual: f[2],
      powersInCombos: f[3],
      passLocksOut: f[4],
      drawAnytime: f[5],
      stackAttacks: f[6],
      lastCardRule: f[7],
      hierarchy: f[8],
      hierarchyPowers: f[9],
      survival: f[10],
      teams: f[11],
      allowBots: f[12],
      spectators: f[13],
      maxCombo: j['combo'] as int,
      drawRule: DrawRule.values.byName(j['draw'] as String),
      attackCount: j['atk'] as int,
      stealCount: j['steal'] as int,
      lastCardPenalty: j['pen'] as int,
      lastCardWindowMs: j['win'] as int,
      events: {
        for (final n in ev.split(',').where((s) => s.isNotEmpty)) ChaosEvent.values.byName(n),
      },
      eventPercent: j['evp'] as int,
      maxRoundSeconds: j['max'] as int,
      botLevel: BotLevel.values.byName(j['bot'] as String),
    );
  }
}
