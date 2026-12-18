/// Arbitre : seule classe autorisée à modifier un [GameState].
/// Entièrement déterministe pour une graine de hasard et une suite d'actions données.
library;

import 'dart:math';

import 'boards.dart';
import 'cards.dart';
import 'config.dart';
import 'rules.dart';
import 'state.dart';

part 'games/table_game.dart';
part 'games/match.dart';
part 'games/president.dart';
part 'games/menteur.dart';
part 'games/bataille.dart';
part 'games/chevaux.dart';
part 'games/plis.dart';
part 'games/rami.dart';
part 'games/puissance4.dart';
part 'games/duels.dart';

class GameEngine {
  GameEngine._(this.state, this.rng);

  /// Arbitre du jeu choisi.
  factory GameEngine(GameState state, Random rng) => switch (state.config.game) {
    Game.chaos => GameEngine._(state, rng),
    Game.quinze || Game.huit => MatchEngine(state, rng),
    Game.president => PresidentEngine(state, rng),
    Game.menteur => MenteurEngine(state, rng),
    Game.bataille => BatailleEngine(state, rng),
    Game.chevaux => ChevauxEngine(state, rng),
    Game.belote => BeloteEngine(state, rng),
    Game.dame => DameEngine(state, rng),
    Game.rami => RamiEngine(state, rng),
    Game.puissance4 => Puissance4Engine(state, rng),
    Game.dames => DamesEngine(state, rng),
    Game.reversi => ReversiEngine(state, rng),
    Game.morpion => MorpionEngine(state, rng),
    Game.navale => NavaleEngine(state, rng),
    Game.yams => YamsEngine(state, rng),
  };

  /// Nouvelle partie. En ligne, [rng] doit être `Random.secure()`.
  factory GameEngine.start(RulesConfig config, List<String> ids, Random rng, int now) {
    final errors = config.copyWith(seats: ids.length).validate();
    if (errors.isNotEmpty) throw ArgumentError('Configuration invalide : $errors');
    if (ids.toSet().length != ids.length) throw ArgumentError('Joueurs en double');
    final st = GameState(config, [
      for (var i = 0; i < ids.length; i++) PlayerState(ids[i], team: config.teams ? i % 2 : i),
    ]);
    return GameEngine(st, rng)..startRound(now);
  }

  final GameState state;
  final Random rng;
  final List<GameEvent> _out = [];

  /// Événements produits depuis le dernier appel.
  List<GameEvent> takeEvents() {
    final r = List.of(_out);
    _out.clear();
    return r;
  }

  void _emit(GameEvent e) => _out.add(e);

  // ---------------------------------------------------------------- Manches

  void startRound(int now) {
    final s = state;
    final prev = List.of(s.roundOrder);
    s
      ..round += 1
      ..draw = (buildDeck(s.config)..shuffle(rng))
      ..discard = []
      ..pile = []
      ..topPower = null
      ..direction = 1
      ..lastPlayer = -1
      ..passed = {}
      ..drawnIds = {}
      ..pending = null
      ..exchanges = []
      ..revolutionUntil = 0
      ..silenceUntil = 0
      ..rushUntil = 0
      ..doublePower = false
      ..eventsFired = 0
      ..roundOrder = []
      ..fallen = []
      ..asked = -1
      ..debt = 0
      ..debtValue = 0
      ..claim = 0
      ..dead = []
      ..fronts = []
      ..faceDown = {}
      ..waiting = {}
      ..horses = []
      ..die = 0
      ..scores = []
      ..dealPts = []
      ..info = {}
      ..roundDeadline = now + s.config.maxRoundSeconds * 1000;
    for (final p in s.players) {
      p
        ..hand = []
        ..rank = 0
        ..preCalled = false
        ..windowUntil = 0
        ..falseReports = 0;
    }
    _setup(prev, now);
    s.version++;
  }

  /// Distribution et premier tour, propres à chaque jeu.
  void _setup(List<int> prev, int now) {
    final s = state, seats = s.activeSeats.toList();
    for (var i = 0; i < s.config.handSize; i++) {
      for (final p in seats) {
        s.players[p].hand.add(s.draw.removeLast());
      }
    }
    _emit(GameEvent('deal', n: s.config.handSize));
    s.current = seats[rng.nextInt(seats.length)];
    if (s.config.hierarchy && prev.length == seats.length && prev.length > 1) {
      _tribute(prev.first, prev.last);
      if (prev.length >= 6) _tribute(prev[1], prev[prev.length - 2]);
    }
    if (s.exchanges.isNotEmpty) {
      s
        ..phase = Phase.exchange
        ..deadline = now + 15000;
    } else {
      _beginTurn(s.current, now);
    }
  }

  /// Le perdant [low] donne sa meilleure carte ; [high] devra en rendre une de son choix.
  /// Sans carte numérique, l'échange de cette paire est annulé (règle de secours).
  void _tribute(int high, int low) {
    final p = state.players[low];
    GameCard? best;
    for (final c in p.hand) {
      if (c.isPower && !state.config.hierarchyPowers) continue;
      if (best == null || c.weight > best.weight) best = c;
    }
    if (best == null) {
      _emit(GameEvent('tributeNone', player: low, target: high));
      return;
    }
    p.hand.remove(best);
    state.players[high].hand.add(best);
    state.exchanges.add([high, low]);
    _emit(GameEvent('tribute', player: low, target: high, n: 1, private: [best], privateTo: {low, high}));
  }

  // ---------------------------------------------------------------- Tours

  int _next(int from) {
    final s = state, n = s.players.length;
    var i = from;
    for (var k = 0; k < n; k++) {
      i = (i + s.direction + n) % n;
      if (!s.players[i].active) continue;
      if (s.config.passLocksOut && s.passed.contains(i)) continue;
      return i;
    }
    return from;
  }

  void _beginTurn(int p, int now) {
    final s = state;
    for (final x in s.players) {
      x.preCalled = false;
    }
    s
      ..turnNo += 1
      ..current = p
      ..drawnIds = {}
      ..pending = null
      ..phase = Phase.turn;
    _emit(GameEvent('turn', player: p));
    _maybeEvent();
    var sec = s.config.turnSeconds;
    if (s.rush) sec = max(4, sec ~/ 2);
    s.deadline = now + sec * 1000;
  }

  void _clearPile() {
    final s = state;
    for (final p in s.pile) {
      s.discard.addAll(p);
    }
    s
      ..pile = []
      ..passed = {};
  }

  /// Passe la main ; si tous les autres ont passé, la pile est gagnée et vidée.
  void _afterPass(int now) {
    final s = state;
    if (s.pile.isNotEmpty && s.activeSeats.where((i) => i != s.lastPlayer).every(s.passed.contains)) {
      final winner = s.lastPlayer;
      _clearPile();
      final leader = s.players[winner].active ? winner : _next(winner);
      _emit(GameEvent('pileWon', player: winner, target: leader));
      _beginTurn(leader, now);
      return;
    }
    if (s.pile.isEmpty && s.activeSeats.every(s.passed.contains)) {
      // Secours : personne ne peut ouvrir (Silence avec des mains pleines de pouvoirs).
      s
        ..silenceUntil = 0
        ..passed = {};
    }
    _beginTurn(_next(s.current), now);
  }

  int _draw(int p, int count, {bool penalty = false}) {
    final s = state;
    final got = <GameCard>[];
    for (var i = 0; i < count; i++) {
      if (s.draw.isEmpty) {
        if (s.discard.isEmpty) break;
        s
          ..draw = (s.discard..shuffle(rng))
          ..discard = [];
        _emit(GameEvent('reshuffle', n: s.draw.length));
      }
      got.add(s.draw.removeLast());
    }
    if (got.isEmpty) return 0;
    s.players[p]
      ..hand.addAll(got)
      ..windowUntil = 0
      ..bump('drawn', got.length);
    _emit(
      GameEvent('draw', player: p, n: got.length, key: penalty ? 'penalty' : null, private: got, privateTo: {p}),
    );
    return got.length;
  }

  // ---------------------------------------------------------------- Actions

  /// Applique une action. Renvoie `null` si elle est acceptée, sinon la clé d'erreur.
  String? apply(String playerId, Map<dynamic, dynamic> a, int now) {
    final p = state.indexOf(playerId);
    if (p < 0) return 'unknownPlayer';
    final err = _act(p, a, now);
    if (err == null) state.version++;
    return err;
  }

  /// Sièges dont une action est attendue.
  Set<int> get awaited => switch (state.phase) {
    Phase.turn => {state.current},
    Phase.reaction => {state.pending!.target},
    Phase.exchange => {for (final e in state.exchanges) e[0]},
    _ => const {},
  };

  String? _act(int p, Map<dynamic, dynamic> a, int now) {
    return switch (a['a']) {
      'play' => _play(p, a, now),
      'draw' => _drawAction(p, a, now),
      'pass' => _pass(p, a, now),
      'react' => _react(p, a, now),
      'call' => _call(p, now),
      'report' => _report(p, a, now),
      'give' => _give(p, a, now),
      _ => 'unknownAction',
    };
  }

  String? _guardTurn(int p, Map<dynamic, dynamic> a) {
    final s = state;
    if (s.phase != Phase.turn) return 'wrongPhase';
    if (s.current != p) return 'notYourTurn';
    if (a['tn'] != null && a['tn'] != s.turnNo) return 'stale';
    return null;
  }

  String? _play(int p, Map<dynamic, dynamic> a, int now) {
    final g = _guardTurn(p, a);
    if (g != null) return g;
    final s = state, me = s.players[p];
    final raw = a['c'];
    if (raw is! List || raw.isEmpty || raw.length > 4) return 'empty';
    final cards = <GameCard>[];
    for (final r in raw) {
      final i = me.hand.indexWhere((c) => c.code == r);
      if (i < 0) return 'notInHand';
      cards.add(me.hand[i]);
    }
    final err = checkPlay(s.table(), cards);
    if (err != null) return err;
    final power = cards.first.power;
    var target = -1;
    if (power != null && power.needsTarget) {
      final t = a['g'];
      if (t is! int || t < 0 || t >= s.players.length || t == p || !s.players[t].active) return 'badTarget';
      target = t;
    }
    if (a['call'] == true && me.hand.length - cards.length == 1) _call(p, now);
    me
      ..hand.removeWhere(cards.contains)
      ..timeouts = 0
      ..bump('played', cards.length);
    if (cards.length > 1) me.bump('combos');
    if (cards.length == 4) me.bump('quads');
    _emit(GameEvent('play', player: p, target: target, n: cards.length, cards: cards));
    if (power == null) {
      if (!s.config.passLocksOut) s.passed = {};
      s
        ..pile.add(cards)
        ..topPower = null
        ..lastPlayer = p;
      _openWindow(p, now);
      _settle(p);
      if (s.phase == Phase.turn) _afterPass(now);
      return null;
    }
    _clearPile();
    s
      ..discard.add(cards.first)
      ..topPower = cards.first
      ..lastPlayer = p;
    me.bump('powers');
    _power(p, power, target, now);
    return null;
  }

  void _power(int p, Power power, int target, int now) {
    final s = state, me = s.players[p];
    var mult = 1;
    if (s.doublePower && (power == Power.attack || power == Power.block || power == Power.steal)) {
      mult = 2;
      s.doublePower = false;
    }
    switch (power) {
      case Power.attack:
        me.bump('attacks');
        _threaten(Pending(Power.attack, p, _next(p), s.config.attackCount * mult), now);
      case Power.block:
        me.bump('blocks');
        _threaten(Pending(Power.block, p, _next(p), mult), now);
      case Power.reverse:
        final duel = s.activeSeats.length == 2;
        s.direction = -s.direction;
        _emit(GameEvent('reverse', player: p, n: s.direction));
        _conclude(p, duel, now);
      case Power.domination:
        _emit(GameEvent('domination', player: p));
        _conclude(p, true, now);
      case Power.shield:
        _conclude(p, false, now);
      case Power.swap:
        final o = s.players[target], mine = me.hand;
        me.hand = o.hand;
        o.hand = mine;
        o.windowUntil = 0;
        me.bump('swaps');
        _emit(GameEvent('swap', player: p, target: target));
        _conclude(p, false, now);
      case Power.chaos:
        _redistribute(p);
        me.bump('chaos');
        _conclude(p, false, now);
      case Power.steal:
        final k = min(s.config.stealCount * mult, me.hand.length);
        final given = <GameCard>[];
        for (var i = 0; i < k; i++) {
          given.add(me.hand.removeAt(rng.nextInt(me.hand.length)));
        }
        s.players[target].hand.addAll(given);
        if (k > 0) s.players[target].windowUntil = 0;
        me.bump('steals');
        _emit(GameEvent('steal', player: p, target: target, n: k, private: given, privateTo: {p, target}));
        _conclude(p, false, now);
    }
  }

  void _redistribute(int from) {
    final s = state;
    final seats = _rotationFrom(from);
    final pool = [for (final i in seats) ...s.players[i].hand]..shuffle(rng);
    final each = pool.length ~/ seats.length;
    for (final i in seats) {
      s.players[i]
        ..hand = [for (var k = 0; k < each; k++) pool.removeLast()]
        ..windowUntil = 0;
    }
    final lucky = List.of(seats)..shuffle(rng);
    for (var k = 0; pool.isNotEmpty; k++) {
      s.players[lucky[k]].hand.add(pool.removeLast());
    }
    _emit(GameEvent('chaos', player: from));
  }

  /// Fin d'un pouvoir : fenêtre « dernière carte », victoires, puis tour suivant.
  void _conclude(int p, bool replay, int now) {
    final s = state;
    _openWindow(p, now);
    _settle(p);
    if (s.phase != Phase.turn) return;
    _beginTurn(replay && s.players[p].active ? p : _next(p), now);
  }

  // ---------------------------------------------------------------- Réactions

  bool _canStack(int p) =>
      state.config.stackAttacks && !state.silence && state.players[p].hand.any((c) => c.power == Power.attack);

  void _threaten(Pending x, int now) {
    final s = state;
    s.pending = x;
    _emit(
      GameEvent(x.power == Power.attack ? 'attack' : 'block', player: x.from, target: x.target, n: x.amount),
    );
    final shield = s.players[x.target].hand.any((c) => c.power == Power.shield);
    if (shield || (x.power == Power.attack && _canStack(x.target))) {
      s
        ..phase = Phase.reaction
        ..deadline = now + s.config.reactionSeconds * 1000;
    } else {
      _hit(now);
    }
  }

  void _hit(int now) {
    final s = state, x = s.pending!;
    s
      ..phase = Phase.turn
      ..pending = null;
    var end = x.target;
    if (x.power == Power.attack) {
      _draw(x.target, x.amount);
      _emit(GameEvent('attackHit', player: x.from, target: x.target, n: x.amount));
    } else {
      _emit(GameEvent('blocked', player: x.from, target: x.target));
      for (var i = 1; i < x.amount; i++) {
        end = _next(end);
      }
    }
    _openWindow(x.from, now);
    _settle(x.from);
    if (s.phase != Phase.turn) return;
    _beginTurn(_next(end), now);
  }

  String? _react(int p, Map<dynamic, dynamic> a, int now) {
    final s = state, x = s.pending;
    if (s.phase != Phase.reaction || x == null) return 'wrongPhase';
    if (x.target != p) return 'notYourTurn';
    final me = s.players[p];
    switch (a['k']) {
      case 'accept':
        _hit(now);
        return null;
      case 'shield':
        final i = me.hand.indexWhere((c) => c.power == Power.shield);
        if (i < 0) return 'noShield';
        final c = me.hand.removeAt(i);
        s
          ..discard.add(c)
          ..topPower = c
          ..phase = Phase.turn
          ..pending = null;
        me
          ..bump('played')
          ..bump('shields');
        _emit(GameEvent('shield', player: p, target: x.from, cards: [c]));
        _openWindow(x.from, now);
        _openWindow(p, now);
        _settle(x.from);
        if (s.phase != Phase.turn) return null;
        _beginTurn(me.active ? p : _next(p), now);
        return null;
      case 'stack':
        if (x.power != Power.attack || !_canStack(p)) return 'cannotStack';
        final c = me.hand.removeAt(me.hand.indexWhere((c) => c.power == Power.attack));
        s
          ..discard.add(c)
          ..topPower = c
          ..phase = Phase.turn;
        me
          ..bump('played')
          ..bump('attacks');
        _emit(GameEvent('play', player: p, n: 1, cards: [c]));
        _openWindow(x.from, now);
        _settle(x.from);
        if (s.phase != Phase.turn) return null;
        _threaten(Pending(Power.attack, p, _next(p), x.amount + s.config.attackCount), now);
        return null;
    }
    return 'unknownAction';
  }

  // ---------------------------------------------------------------- Pioche et passe

  String? _drawAction(int p, Map<dynamic, dynamic> a, int now) {
    final g = _guardTurn(p, a);
    if (g != null) return g;
    final s = state, c = s.config, me = s.players[p];
    if (c.drawRule == DrawRule.none) return 'drawDisabled';
    if (s.drawnIds.isNotEmpty) return 'alreadyDrew';
    if (!c.drawAnytime && hasLegalPlay(s.table(), me.hand)) return 'canPlay';
    if (s.draw.isEmpty && s.discard.isEmpty) return 'noCards';
    me.timeouts = 0;
    final tries = c.drawRule == DrawRule.untilPlayable ? 5 : 1;
    for (var i = 0; i < tries; i++) {
      if (_draw(p, 1) == 0) break;
      s.drawnIds.add(me.hand.last.id);
      if (hasLegalPlay(s.table(), me.hand)) return null;
    }
    // Rien de jouable : le tour se termine comme une passe.
    s.passed.add(p);
    _emit(GameEvent('pass', player: p, key: 'drew'));
    _afterPass(now);
    return null;
  }

  String? _pass(int p, Map<dynamic, dynamic> a, int now) {
    final g = _guardTurn(p, a);
    if (g != null) return g;
    final s = state;
    if (s.pile.isEmpty && s.drawnIds.isEmpty && hasLegalPlay(s.table(), s.players[p].hand)) return 'mustLead';
    s.players[p].timeouts = 0;
    s.passed.add(p);
    _emit(GameEvent('pass', player: p));
    _afterPass(now);
    return null;
  }

  // ---------------------------------------------------------------- Dernière carte

  void _openWindow(int p, int now) {
    final s = state, me = s.players[p];
    if (!s.config.lastCardRule || !me.active || me.hand.length != 1 || me.preCalled) return;
    me.windowUntil = now + s.config.lastCardWindowMs;
    _emit(GameEvent('lastCard', player: p));
  }

  String? _call(int p, int now) {
    final s = state, me = s.players[p];
    if (!s.config.lastCardRule) return 'ruleDisabled';
    if (!me.active) return 'notActive';
    if (me.windowUntil > now) {
      me.windowUntil = 0;
    } else if (s.phase == Phase.turn &&
        s.current == p &&
        me.hand.length >= 2 &&
        me.hand.length <= 5 &&
        !me.preCalled) {
      me.preCalled = true;
    } else {
      return 'cannotCall';
    }
    _emit(GameEvent('called', player: p));
    return null;
  }

  String? _report(int p, Map<dynamic, dynamic> a, int now) {
    final s = state, t = a['g'];
    if (!s.config.lastCardRule) return 'ruleDisabled';
    if (t is! int || t < 0 || t >= s.players.length || t == p) return 'badTarget';
    final me = s.players[p];
    if (me.falseReports >= 3) return 'reportsBlocked';
    if (s.players[t].windowUntil <= now || !s.players[t].active) {
      me.falseReports++;
      return 'noWindow';
    }
    s.players[t].windowUntil = 0;
    me.bump('reports');
    _emit(GameEvent('reported', player: p, target: t, n: s.config.lastCardPenalty));
    _draw(t, s.config.lastCardPenalty, penalty: true);
    return null;
  }

  // ---------------------------------------------------------------- Hiérarchie

  String? _give(int p, Map<dynamic, dynamic> a, int now) {
    final s = state;
    if (s.phase != Phase.exchange) return 'wrongPhase';
    final i = s.exchanges.indexWhere((e) => e[0] == p);
    if (i < 0) return 'notYourTurn';
    final k = s.players[p].hand.indexWhere((c) => c.code == a['c']);
    if (k < 0) return 'notInHand';
    _finishExchange(i, k, now);
    return null;
  }

  void _finishExchange(int i, int cardIndex, int now) {
    final s = state, e = s.exchanges.removeAt(i);
    final c = s.players[e[0]].hand.removeAt(cardIndex);
    s.players[e[1]].hand.add(c);
    _emit(
      GameEvent('tribute', player: e[0], target: e[1], n: 1, private: [c], privateTo: {e[0], e[1]}),
    );
    if (s.exchanges.isEmpty) _beginTurn(s.current, now);
  }

  // ---------------------------------------------------------------- Horloge

  /// À appeler régulièrement. Renvoie `true` si l'état a changé.
  bool tick(int now) {
    final s = state;
    if (s.phase == Phase.roundEnd || s.phase == Phase.gameEnd) return false;
    if (now >= s.roundDeadline) {
      _emit(GameEvent('timeUp'));
      _finishByTime();
      s.version++;
      return true;
    }
    if (now < s.deadline) return false;
    switch (s.phase) {
      case Phase.reaction:
        _hit(now);
      case Phase.exchange:
        _exchangeTimeout(now);
      default:
        _timeout(now);
    }
    s.version++;
    return true;
  }

  void _exchangeTimeout(int now) {
    final h = state.players[state.exchanges.first[0]].hand;
    var low = 0;
    for (var i = 1; i < h.length; i++) {
      if (h[i].weight < h[low].weight) low = i;
    }
    _finishExchange(0, low, now);
  }

  void _timeout(int now) {
    final s = state, p = s.current, me = s.players[p], missed = me.timeouts + 1;
    _emit(GameEvent('timeout', player: p));
    if (_pass(p, const {}, now) != null) {
      // Ouverture obligatoire : pose de la plus petite carte possible.
      final plays = legalPlays(s.table(), me.hand).where((x) => x.length == 1).toList()
        ..sort((a, b) => a.first.weight.compareTo(b.first.weight));
      final c = plays.first.first;
      final target = _rotationFrom(p).firstWhere((i) => i != p);
      _play(p, {
        'c': [c.code],
        'g': target,
      }, now);
    }
    me.timeouts = missed;
  }

  // ---------------------------------------------------------------- Fin de manche

  /// Joueurs actifs dans le sens de rotation, en commençant par [from].
  List<int> _rotationFrom(int from) {
    final s = state, n = s.players.length;
    return [
      for (var k = 0; k < n; k++)
        if (s.players[(from + k * (s.direction + n)) % n].active) (from + k * (s.direction + n)) % n,
    ];
  }

  /// Valide les victoires dans l'ordre de rotation à partir de [from].
  void _settle(int from) {
    final s = state;
    for (final i in _rotationFrom(from)) {
      if (s.players[i].hand.isEmpty) _place(i);
    }
    final rest = s.activeSeats.toList();
    if (rest.length > 1) return;
    if (rest.length == 1) _place(rest.first);
    _endRound();
  }

  void _place(int i) {
    final s = state;
    s.roundOrder.add(i);
    s.players[i]
      ..rank = s.roundOrder.length
      ..windowUntil = 0;
    _emit(GameEvent('finish', player: i, n: s.roundOrder.length));
  }

  void _finishByTime() {
    final s = state;
    final order = _rotationFrom(s.current);
    int sum(int i) => s.players[i].hand.fold(0, (a, c) => a + c.weight);
    final sorted = List.of(order)
      ..sort((a, b) {
        var r = s.players[a].hand.length.compareTo(s.players[b].hand.length);
        if (r == 0) r = sum(a).compareTo(sum(b));
        if (r == 0) r = order.indexOf(a).compareTo(order.indexOf(b));
        return r;
      });
    sorted.forEach(_place);
    _endRound();
  }

  void _endRound() {
    final s = state, n = s.roundOrder.length;
    s
      ..pending = null
      ..drawnIds = {}
      ..phase = Phase.roundEnd;
    for (var r = 1; r <= n; r++) {
      final p = s.players[s.roundOrder[r - 1]];
      p
        ..lastRank = r
        ..points += roundPoints(r, n);
      if (r == 1) p.firsts++;
    }
    if (s.config.survival) s.players[s.roundOrder.last].eliminatedRound = s.round;
    _emit(GameEvent('roundEnd', n: s.round));
    final over = s.config.survival
        ? s.players.where((p) => p.eliminatedRound == 0).length == 1
        : s.round >= s.config.rounds;
    if (over) {
      s.phase = Phase.gameEnd;
      _emit(GameEvent('gameEnd'));
    }
  }

  /// Classement final (sièges, du premier au dernier).
  static List<int> finalRanking({
    required RulesConfig config,
    required int count,
    required int Function(int) points,
    required int Function(int) firsts,
    required int Function(int) lastRank,
    required int Function(int) eliminated,
    required int Function(int) team,
  }) {
    final teamPts = <int, int>{};
    for (var i = 0; i < count; i++) {
      teamPts[team(i)] = (teamPts[team(i)] ?? 0) + points(i);
    }
    int alive(int i) => eliminated(i) == 0 ? 1 << 20 : eliminated(i);
    return List.generate(count, (i) => i)..sort((a, b) {
      var r = 0;
      if (config.survival) r = alive(b).compareTo(alive(a));
      if (r == 0 && config.teams) {
        r = teamPts[team(b)]!.compareTo(teamPts[team(a)]!);
        if (r == 0) r = team(a).compareTo(team(b));
      }
      if (r == 0) r = points(b).compareTo(points(a));
      if (r == 0) r = firsts(b).compareTo(firsts(a));
      if (r == 0) r = lastRank(a).compareTo(lastRank(b));
      return r == 0 ? a.compareTo(b) : r;
    });
  }

  static List<int> rankingOf(GameView v) => finalRanking(
    config: v.config,
    count: v.players.length,
    points: (i) => v.players[i].points,
    firsts: (i) => v.players[i].firsts,
    lastRank: (i) => v.players[i].lastRank,
    eliminated: (i) => v.players[i].eliminatedRound,
    team: (i) => v.players[i].team,
  );

  // ---------------------------------------------------------------- Événements Chaos

  /// Au plus 8 événements par manche : ils ne peuvent pas empêcher une fin de partie.
  void _maybeEvent() {
    final s = state, c = s.config;
    if (c.events.isEmpty || c.eventPercent == 0 || s.eventsFired >= 8 || s.turnNo < 3) return;
    if (rng.nextInt(100) >= c.eventPercent) return;
    fireEvent(c.events.elementAt(rng.nextInt(c.events.length)));
  }

  void fireEvent(ChaosEvent e) {
    final s = state, seats = _rotationFrom(s.current), n = seats.length;
    s.eventsFired++;
    s.players[s.current].bump('events');
    _emit(GameEvent('event', player: s.current, key: e.name));
    switch (e) {
      case ChaosEvent.storm:
        for (final i in seats) {
          _draw(i, 2);
        }
      case ChaosEvent.reversal:
        s.direction = -s.direction;
      case ChaosEvent.reshuffle:
        _redistribute(s.current);
      case ChaosEvent.royalTax:
        var low = seats.first;
        for (final i in seats) {
          if (s.players[i].hand.length < s.players[low].hand.length) low = i;
        }
        _draw(low, 1);
      case ChaosEvent.revolution:
        s.revolutionUntil = s.turnNo + 2 * n;
      case ChaosEvent.doublePower:
        s.doublePower = true;
      case ChaosEvent.silence:
        s.silenceUntil = s.turnNo + 2 * n;
      case ChaosEvent.rush:
        s.rushUntil = s.turnNo + 2 * n;
      case ChaosEvent.gift:
        final gifts = [
          for (final i in seats) s.players[i].hand.removeAt(rng.nextInt(s.players[i].hand.length)),
        ];
        for (var k = 0; k < n; k++) {
          final to = seats[(k + 1) % n];
          s.players[to]
            ..hand.add(gifts[k])
            ..windowUntil = 0;
          _emit(
            GameEvent('gift', player: seats[k], target: to, n: 1, private: [gifts[k]], privateTo: {seats[k], to}),
          );
        }
    }
  }
}
