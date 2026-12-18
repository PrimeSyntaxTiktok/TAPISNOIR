/// État complet d'une partie (côté arbitre) et vue filtrée envoyée à chaque joueur.
library;

import 'boards.dart';
import 'cards.dart';
import 'config.dart';
import 'rules.dart';

enum Phase { exchange, turn, reaction, roundEnd, gameEnd }

class PlayerState {
  PlayerState(this.id, {this.team = 0});

  final String id;
  final int team;
  List<GameCard> hand = [];

  /// Rang obtenu dans la manche (0 = encore actif).
  int rank = 0;

  /// Manche d'élimination en mode Survie (0 = en lice).
  int eliminatedRound = 0;
  int points = 0, firsts = 0, lastRank = 0;
  bool preCalled = false;
  int windowUntil = 0;
  int falseReports = 0;
  int timeouts = 0;
  Map<String, int> stats = {};

  bool get active => rank == 0 && eliminatedRound == 0;
  void bump(String k, [int n = 1]) => stats[k] = (stats[k] ?? 0) + n;

  Map<String, dynamic> toJson() => {
    'id': id, 'tm': team, 'hand': GameCard.codes(hand), 'rank': rank, 'el': eliminatedRound, //
    'pts': points, 'f': firsts, 'lr': lastRank, 'pc': preCalled, 'w': windowUntil,
    'fr': falseReports, 'to': timeouts, 'st': stats,
  };

  static PlayerState fromJson(Map<dynamic, dynamic> j) => PlayerState(j['id'] as String, team: j['tm'] as int)
    ..hand = GameCard.parseAll(j['hand'])
    ..rank = j['rank'] as int
    ..eliminatedRound = j['el'] as int
    ..points = j['pts'] as int
    ..firsts = j['f'] as int
    ..lastRank = j['lr'] as int
    ..preCalled = j['pc'] as bool
    ..windowUntil = j['w'] as int
    ..falseReports = j['fr'] as int
    ..timeouts = j['to'] as int
    ..stats = {...?(j['st'] as Map?)?.cast<String, int>()};
}

/// Attaque ou blocage en attente d'un éventuel bouclier.
class Pending {
  Pending(this.power, this.from, this.target, this.amount);
  final Power power;
  final int from, target, amount;

  List<dynamic> toJson() => [power.name, from, target, amount];
  static Pending fromJson(List<dynamic> j) =>
      Pending(Power.values.byName(j[0] as String), j[1] as int, j[2] as int, j[3] as int);
}

List<int> _ints(dynamic l) => [for (final x in (l as List? ?? const [])) x as int];

class GameState {
  GameState(this.config, this.players);

  final RulesConfig config;
  final List<PlayerState> players;
  List<GameCard> draw = [];
  List<GameCard> discard = [];

  /// Poses successives de la pile active.
  List<List<GameCard>> pile = [];
  GameCard? topPower;
  int current = 0, direction = 1, lastPlayer = -1;
  Set<int> passed = {};
  Set<int> drawnIds = {};
  Phase phase = Phase.turn;
  Pending? pending;

  /// Échanges de hiérarchie attendus : [donneur, receveur].
  List<List<int>> exchanges = [];
  int round = 0, turnNo = 0, version = 0;
  int deadline = 0, roundDeadline = 0;
  int revolutionUntil = 0, silenceUntil = 0, rushUntil = 0;
  bool doublePower = false;
  int eventsFired = 0;
  List<int> roundOrder = [];

  /// Perdants d'office, du premier tombé au dernier.
  List<int> fallen = [];

  /// Couleur imposée par une carte noire ou un huit (index de [Suit] ou de [Pip]), −1 sinon.
  int asked = -1;

  /// Cartes à piocher en attente et valeur du +N qui les a créées.
  int debt = 0, debtValue = 0;

  /// Menteur : valeur annoncée sur le tas (0 = tas vide) et valeurs sorties du jeu.
  int claim = 0;
  List<int> dead = [];

  /// Bataille : cartes sorties devant chaque joueur, dont certaines face cachée.
  List<List<GameCard>> fronts = [];
  Set<int> faceDown = {};

  /// Bataille : joueurs qui doivent encore retourner une carte.
  Set<int> waiting = {};

  /// Petits chevaux : case de chaque cheval (0 = écurie) et dé du tour (0 = à lancer).
  List<List<int>> horses = [];
  int die = 0;

  /// Belote, Dame de pique, Rami : score cumulé, points de la donne et réglages du jeu.
  /// Les clés de [info] qui commencent par `_` restent secrètes.
  List<int> scores = [], dealPts = [];
  Map<String, int> info = {};

  bool get revolution => turnNo < revolutionUntil;
  bool get silence => turnNo < silenceUntil;
  bool get rush => turnNo < rushUntil;
  Iterable<int> get activeSeats sync* {
    for (var i = 0; i < players.length; i++) {
      if (players[i].active) yield i;
    }
  }

  int indexOf(String id) => players.indexWhere((p) => p.id == id);

  TableContext table() => TableContext(
    config: config,
    pile: pile.isEmpty ? const [] : pile.last,
    revolution: revolution,
    silence: silence,
    drawn: drawnIds,
    asked: asked,
    debt: debtValue,
  );

  /// Toutes les cartes en jeu (contrôle d'intégrité).
  List<GameCard> get allCards => [
    ...draw,
    ...discard,
    for (final p in pile) ...p,
    for (final f in fronts) ...f,
    for (final p in players) ...p.hand,
  ];

  Map<String, dynamic> toJson() => {
    'cfg': config.toJson(),
    'pl': [for (final p in players) p.toJson()],
    'draw': GameCard.codes(draw),
    'disc': GameCard.codes(discard),
    'pile': [for (final p in pile) GameCard.codes(p)],
    'top': topPower?.code,
    'cur': current, 'dir': direction, 'last': lastPlayer, //
    'passed': passed.toList(), 'drawn': drawnIds.toList(), 'ph': phase.name,
    'pend': pending?.toJson(), 'ex': exchanges,
    'r': round, 'tn': turnNo, 'v': version, 'dl': deadline, 'rdl': roundDeadline,
    'rev': revolutionUntil, 'sil': silenceUntil, 'rush': rushUntil, 'dbl': doublePower,
    'ef': eventsFired, 'ord': roundOrder,
    if (config.game != Game.chaos) ...{
      'fall': fallen, 'ask': asked, 'debt': debt, 'dv': debtValue, 'clm': claim, 'dead': dead, //
      'fr': [for (final f in fronts) GameCard.codes(f)], 'fd': faceDown.toList(), 'wt': waiting.toList(),
      'hz': horses, 'die': die, 'sc': scores, 'dp': dealPts, 'inf': info,
    },
  };

  static GameState fromJson(Map<dynamic, dynamic> j) =>
      GameState(
          RulesConfig.fromJson(j['cfg'] as Map),
          [for (final p in j['pl'] as List) PlayerState.fromJson(p as Map)],
        )
        ..draw = GameCard.parseAll(j['draw'])
        ..discard = GameCard.parseAll(j['disc'])
        ..pile = [for (final p in (j['pile'] as List? ?? const [])) GameCard.parseAll(p)]
        ..topPower = j['top'] == null ? null : GameCard.parse(j['top'] as String)
        ..current = j['cur'] as int
        ..direction = j['dir'] as int
        ..lastPlayer = j['last'] as int
        ..passed = _ints(j['passed']).toSet()
        ..drawnIds = _ints(j['drawn']).toSet()
        ..phase = Phase.values.byName(j['ph'] as String)
        ..pending = j['pend'] == null ? null : Pending.fromJson(j['pend'] as List)
        ..exchanges = [for (final e in (j['ex'] as List? ?? const [])) _ints(e)]
        ..round = j['r'] as int
        ..turnNo = j['tn'] as int
        ..version = j['v'] as int
        ..deadline = j['dl'] as int
        ..roundDeadline = j['rdl'] as int
        ..revolutionUntil = j['rev'] as int
        ..silenceUntil = j['sil'] as int
        ..rushUntil = j['rush'] as int
        ..doublePower = j['dbl'] as bool
        ..eventsFired = j['ef'] as int
        ..roundOrder = _ints(j['ord'])
        ..fallen = _ints(j['fall'])
        ..asked = j['ask'] as int? ?? -1
        ..debt = j['debt'] as int? ?? 0
        ..debtValue = j['dv'] as int? ?? 0
        ..claim = j['clm'] as int? ?? 0
        ..dead = _ints(j['dead'])
        ..fronts = [for (final f in (j['fr'] as List? ?? const [])) GameCard.parseAll(f)]
        ..faceDown = _ints(j['fd']).toSet()
        ..waiting = _ints(j['wt']).toSet()
        ..horses = [for (final h in (j['hz'] as List? ?? const [])) _ints(h)]
        ..die = j['die'] as int? ?? 0
        ..scores = _ints(j['sc'])
        ..dealPts = _ints(j['dp'])
        ..info = {...?(j['inf'] as Map?)?.cast<String, int>()};

  /// Vue d'un joueur : jamais le contenu des mains adverses ni de la pioche.
  /// Plateaux vus par [me] : à la Bataille navale, la flotte adverse reste cachée pendant la manche.
  List<List<int>> _boards(int me) => config.game != Game.navale || phase == Phase.roundEnd || phase == Phase.gameEnd
      ? horses
      : [for (var i = 0; i < horses.length; i++) i == me ? horses[i] : navaleMask(horses[i])];

  Map<String, dynamic> viewFor(String? playerId, int now) {
    final me = playerId == null ? -1 : indexOf(playerId);
    return {
      'me': me,
      'cfg': config.toJson(),
      'pl': [
        for (final p in players)
          {
            'id': p.id, 'tm': p.team, 'n': p.hand.length, 'rank': p.rank, 'el': p.eliminatedRound, //
            'pts': p.points, 'f': p.firsts, 'lr': p.lastRank, 'w': p.windowUntil > now,
            if (phase == Phase.gameEnd) 'st': p.stats,
          },
      ],
      // À la Bataille, personne ne connaît son propre paquet.
      'hand': me < 0 || config.game == Game.bataille ? const <String>[] : GameCard.codes(players[me].hand),
      'draw': draw.length,
      'seen': GameCard.codes(discard),
      if (config.game == Game.menteur) 'sz': [for (final p in pile) p.length] else 'pile': [for (final p in pile) GameCard.codes(p)],
      'top': topPower?.code,
      'cur': current, 'dir': direction, 'last': lastPlayer, 'passed': passed.toList(), //
      'drawn': me == current ? drawnIds.toList() : const <int>[],
      'drew': drawnIds.isNotEmpty,
      'pc': me >= 0 && players[me].preCalled,
      'ph': phase.name, 'pend': pending?.toJson(), 'ex': exchanges,
      'r': round, 'tn': turnNo, 'v': version,
      'left': deadline - now, 'rleft': roundDeadline - now,
      'rev': revolution ? revolutionUntil - turnNo : 0,
      'sil': silence ? silenceUntil - turnNo : 0,
      'rush': rush ? rushUntil - turnNo : 0,
      'dbl': doublePower, 'ord': roundOrder,
      if (config.game != Game.chaos) ...{
        'fall': fallen, 'ask': asked, 'debt': debt, 'dv': debtValue, 'clm': claim, 'dead': dead, //
        if (fronts.isNotEmpty) 'fr': [for (final f in fronts) [for (final c in f) faceDown.contains(c.id) ? '' : c.code]],
        'wt': waiting.toList(), if (horses.isNotEmpty) 'hz': _boards(me), 'die': die,
        if (scores.isNotEmpty) 'sc': scores,
        if (dealPts.isNotEmpty) 'dp': dealPts,
        'inf': {
          for (final e in info.entries)
            if (!e.key.startsWith('_')) e.key: e.value,
        },
      },
    };
  }
}

class PublicPlayer {
  PublicPlayer.fromJson(Map<dynamic, dynamic> j)
    : id = j['id'] as String,
      team = j['tm'] as int,
      count = j['n'] as int,
      rank = j['rank'] as int,
      eliminatedRound = j['el'] as int,
      points = j['pts'] as int,
      firsts = j['f'] as int,
      lastRank = j['lr'] as int,
      windowOpen = j['w'] as bool,
      stats = {...?(j['st'] as Map?)?.cast<String, int>()};

  final String id;
  final int team, count, rank, eliminatedRound, points, firsts, lastRank;
  final bool windowOpen;
  final Map<String, int> stats;
  bool get active => rank == 0 && eliminatedRound == 0;
}

/// Ce qu'un client (humain ou bot) connaît de la partie.
class GameView {
  GameView.fromJson(Map<dynamic, dynamic> j)
    : me = j['me'] as int,
      config = RulesConfig.fromJson(j['cfg'] as Map),
      players = [for (final p in j['pl'] as List) PublicPlayer.fromJson(p as Map)],
      hand = GameCard.parseAll(j['hand']),
      drawCount = j['draw'] as int,
      seen = GameCard.parseAll(j['seen']),
      pile = [for (final p in (j['pile'] as List? ?? const [])) GameCard.parseAll(p)],
      topPower = j['top'] == null ? null : GameCard.parse(j['top'] as String),
      current = j['cur'] as int,
      direction = j['dir'] as int,
      lastPlayer = j['last'] as int,
      passed = _ints(j['passed']).toSet(),
      drawnIds = _ints(j['drawn']).toSet(),
      drew = j['drew'] as bool,
      preCalled = j['pc'] as bool,
      phase = Phase.values.byName(j['ph'] as String),
      pending = j['pend'] == null ? null : Pending.fromJson(j['pend'] as List),
      exchanges = [for (final e in (j['ex'] as List? ?? const [])) _ints(e)],
      round = j['r'] as int,
      turnNo = j['tn'] as int,
      version = j['v'] as int,
      leftMs = j['left'] as int,
      roundLeftMs = j['rleft'] as int,
      revolution = j['rev'] as int,
      silence = j['sil'] as int,
      rush = j['rush'] as int,
      doublePower = j['dbl'] as bool,
      roundOrder = _ints(j['ord']),
      fallen = _ints(j['fall']),
      asked = j['ask'] as int? ?? -1,
      debt = j['debt'] as int? ?? 0,
      debtValue = j['dv'] as int? ?? 0,
      claim = j['clm'] as int? ?? 0,
      dead = _ints(j['dead']),
      sizes = _ints(j['sz']),
      fronts = [
        for (final f in (j['fr'] as List? ?? const []))
          [for (final c in f as List) (c as String).isEmpty ? null : GameCard.parse(c)],
      ],
      waiting = _ints(j['wt']).toSet(),
      horses = [for (final h in (j['hz'] as List? ?? const [])) _ints(h)],
      die = j['die'] as int? ?? 0,
      scores = _ints(j['sc']),
      dealPts = _ints(j['dp']),
      info = {...?(j['inf'] as Map?)?.cast<String, int>()};

  final int me;
  final RulesConfig config;
  final List<PublicPlayer> players;
  final List<GameCard> hand;
  final int drawCount;
  final List<GameCard> seen;
  final List<List<GameCard>> pile;
  final GameCard? topPower;
  final int current, direction, lastPlayer;
  final Set<int> passed, drawnIds;
  final bool drew, preCalled;
  final Phase phase;
  final Pending? pending;
  final List<List<int>> exchanges;
  final int round, turnNo, version, leftMs, roundLeftMs;
  final int revolution, silence, rush;
  final bool doublePower;
  final List<int> roundOrder, fallen;

  /// Couleur imposée, dette de pioche : voir [GameState].
  final int asked, debt, debtValue;

  /// Menteur : valeur annoncée, valeurs sorties et taille de chaque pose du tas.
  final int claim;
  final List<int> dead, sizes;

  /// Bataille : cartes sorties (`null` = face cachée) et joueurs attendus.
  final List<List<GameCard?>> fronts;
  final Set<int> waiting;
  final List<List<int>> horses;
  final int die;
  final List<int> scores, dealPts;
  final Map<String, int> info;

  /// Atout de la Belote (index de [Pip]), −1 sinon.
  int get trump => info['tr'] ?? -1;

  /// Table figée un instant (pli complet ou fin de donne).
  bool get hold => info['hold'] != null;

  /// Pli en cours, dans l'ordre joué.
  List<GameCard> get trick {
    final n = players.length, l = info['lead'] ?? 0;
    if (fronts.length != n) return const [];
    return [
      for (var k = 0; k < n; k++)
        if (fronts[(l + k) % n].isNotEmpty) ?fronts[(l + k) % n].first,
    ];
  }

  Game get game => config.game;
  bool get myTurn => phase == Phase.turn && !hold && (game == Game.bataille ? waiting.contains(me) : current == me);

  /// Menteur : on peut douter de la dernière pose d'un autre joueur.
  bool get canDoubt => game == Game.menteur && phase == Phase.turn && claim > 0 && me >= 0 && me != lastPlayer && players[me].active;
  bool get mustReact => phase == Phase.reaction && pending?.target == me;
  bool get mustExchange => phase == Phase.exchange && exchanges.any((e) => e[0] == me);
  Iterable<int> get activeSeats sync* {
    for (var i = 0; i < players.length; i++) {
      if (players[i].active) yield i;
    }
  }

  TableContext get table => TableContext(
    config: config,
    pile: pile.isEmpty ? const [] : pile.last,
    revolution: revolution > 0,
    silence: silence > 0,
    drawn: drawnIds,
    asked: asked,
    debt: debtValue,
  );

  late final List<List<GameCard>> plays = !myTurn
      ? const []
      : switch (game) {
          Game.belote => (info['bid'] ?? 0) == 0 ? [for (final c in beloteLegal(hand, trick, trump)) [c]] : const [],
          Game.dame => [for (final c in dameLegal(hand, trick, broken: info['hb'] == 1, first: info['first'] == 1)) [c]],
          Game.rami => drew ? [for (final c in hand) [c]] : const [],
          Game.puissance4 || Game.dames || Game.reversi || Game.morpion || Game.navale || Game.yams => const [],
          _ => legalPlays(table, hand),
        };

  bool get canDraw =>
      game == Game.rami ? myTurn && !drew : myTurn &&
      (game == Game.chaos || config.dealsHand) &&
      !drew &&
      config.drawRule != DrawRule.none &&
      (drawCount > 0 || seen.isNotEmpty) &&
      (config.drawAnytime || plays.isEmpty);

  bool get canPass => switch (game) {
    Game.chaos => myTurn && (pile.isNotEmpty || drew || plays.isEmpty),
    Game.quinze || Game.huit => myTurn && drew,
    Game.president => myTurn && pile.isNotEmpty,
    _ => false,
  };
}

/// Événement destiné aux animations, sons et journaux. [private] n'est lu que par [privateTo].
class GameEvent {
  GameEvent(
    this.type, {
    this.player = -1,
    this.target = -1,
    this.n = 0,
    this.cards = const [],
    this.key,
    this.private = const [],
    this.privateTo = const {},
  });

  final String type;
  final int player, target, n;
  final List<GameCard> cards;
  final String? key;
  final List<GameCard> private;
  final Set<int> privateTo;

  Map<String, dynamic> toJson(int viewer) => {
    't': type,
    if (player >= 0) 'p': player,
    if (target >= 0) 'g': target,
    if (n != 0) 'n': n,
    if (key != null) 'k': key,
    if (cards.isNotEmpty) 'c': GameCard.codes(cards),
    if (private.isNotEmpty && privateTo.contains(viewer)) 'x': GameCard.codes(private),
  };

  factory GameEvent.fromJson(Map<dynamic, dynamic> j) => GameEvent(
    j['t'] as String,
    player: j['p'] as int? ?? -1,
    target: j['g'] as int? ?? -1,
    n: j['n'] as int? ?? 0,
    key: j['k'] as String?,
    cards: GameCard.parseAll(j['c']),
    private: GameCard.parseAll(j['x']),
  );
}
