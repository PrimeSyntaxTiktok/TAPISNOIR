part of '../engine.dart';

/// Socle des jeux de plis : chacun pose une carte devant soi, la plus forte ramasse.
/// [GameState.fronts] tient le pli en cours ; `info['hold']` fige la table un instant
/// (1 = pli complet, 2 = fin de donne) avant la suite.
abstract class TrickGame extends TableGame {
  TrickGame(super.state, super.rng);

  int get _trump => state.info['tr'] ?? -1;
  int _rankOf(GameCard c, int trump);
  List<GameCard> _legal(int p);
  void _onCard(int p, GameCard c) {}
  void _scoreTrick(int w, List<GameCard> t, bool last);
  void _endDeal(int now);
  void _nextDeal(int now);

  /// Cartes du pli en cours, dans l'ordre joué.
  List<GameCard> get _trick {
    final s = state, n = s.players.length, l = s.info['lead'] ?? 0;
    return [
      for (var k = 0; k < n; k++)
        if (s.fronts.length == n && s.fronts[(l + k) % n].isNotEmpty) s.fronts[(l + k) % n].first,
    ];
  }

  void _emptyFronts() => state
    ..fronts = [for (final _ in state.players) <GameCard>[]]
    ..faceDown = {};

  void _newTrick(int leader, int now) {
    _emptyFronts();
    state.info
      ..['lead'] = leader
      ..remove('hold');
    _beginTurn(leader, now);
  }

  void _hold(int kind, int ms, int now) {
    state
      ..info['hold'] = kind
      ..turnNo += 1
      ..deadline = now + ms;
  }

  @override
  Set<int> get awaited => state.info['hold'] != null ? const {} : super.awaited;

  @override
  String? _play(int p, Map<dynamic, dynamic> a, int now) {
    if (state.info['hold'] != null) return 'wrongPhase';
    final g = _guardTurn(p, a);
    if (g != null) return g;
    final cards = _pick(p, a['c']);
    if (cards == null || cards.length != 1) return 'notInHand';
    if (!_legal(p).contains(cards.first)) return 'notPlayable';
    _lay(p, cards.first, now);
    return null;
  }

  void _lay(int p, GameCard c, int now) {
    final s = state, me = s.players[p];
    me.hand.remove(c);
    me
      ..timeouts = 0
      ..bump('played');
    s
      ..fronts[p] = [c]
      ..lastPlayer = p;
    _emit(GameEvent('play', player: p, n: 1, cards: [c]));
    _onCard(p, c);
    final t = _trick, n = s.players.length;
    if (t.length < n) {
      _beginTurn((p + 1) % n, now);
      return;
    }
    final w = ((s.info['lead'] ?? 0) + trickWinner(t, _trump, _rankOf)) % n;
    s
      ..current = w
      ..lastPlayer = w;
    _emit(GameEvent('trickWon', player: w, cards: t));
    _hold(1, 1400, now);
  }

  void _collect(int now) {
    final s = state, w = s.current, t = _trick, last = s.players.every((x) => x.hand.isEmpty);
    s.discard.addAll(t);
    s.players[w].bump('tricks');
    _emit(GameEvent('collect', player: w, n: t.length));
    _scoreTrick(w, t, last);
    if (last) {
      _emptyFronts();
      s.info.remove('hold');
      _endDeal(now);
    } else {
      _newTrick(w, now);
    }
  }

  @override
  void _timeout(int now) {
    final s = state;
    switch (s.info['hold']) {
      case 1:
        _collect(now);
        return;
      case 2:
        s.info.remove('hold');
        _nextDeal(now);
        return;
    }
    final p = s.current, missed = s.players[p].timeouts + 1;
    _emit(GameEvent('timeout', player: p));
    final l = List.of(_legal(p))..sort((a, b) => _rankOf(a, _trump).compareTo(_rankOf(b, _trump)));
    _lay(p, l.first, now);
    s.players[p].timeouts = missed;
  }

  @override
  String? _drawAction(int p, Map<dynamic, dynamic> a, int now) => 'drawDisabled';

  @override
  String? _pass(int p, Map<dynamic, dynamic> a, int now) => 'cannotPass';
}

// ---------------------------------------------------------------- Belote

/// La Belote à quatre, en deux équipes face à face (sièges 0-2 contre 1-3), partie en 501.
class BeloteEngine extends TrickGame {
  BeloteEngine(super.state, super.rng);

  static const int target = 501;

  @override
  int _rankOf(GameCard c, int trump) => beloteRank(c, trump);

  @override
  List<GameCard> _legal(int p) => state.info['bid'] == 0 ? beloteLegal(state.players[p].hand, _trick, _trump) : const [];

  @override
  void _setup(List<int> prev, int now) {
    state
      ..scores = [0, 0]
      ..info['dealer'] = rng.nextInt(4);
    _nextDeal(now);
  }

  @override
  void _nextDeal(int now) {
    final s = state, d = s.info['dealer']!;
    s
      ..draw = (buildDeck(s.config)..shuffle(rng))
      ..discard = []
      ..dealPts = [0, 0];
    for (final p in s.players) {
      p.hand = [];
    }
    for (var k = 1; k <= 4; k++) {
      for (var j = 0; j < 5; j++) {
        s.players[(d + k) % 4].hand.add(s.draw.removeLast());
      }
    }
    s.pile = [
      [s.draw.removeLast()],
    ];
    s.info
      ..['tr'] = -1
      ..['tk'] = -1
      ..['bid'] = 1
      ..['_bel'] = -1
      ..['belN'] = 0
      ..['t0'] = 0
      ..['t1'] = 0
      ..remove('lead')
      ..remove('hold');
    _emptyFronts();
    _emit(GameEvent('deal', n: 5));
    _beginTurn((d + 1) % 4, now);
  }

  @override
  String? _act(int p, Map<dynamic, dynamic> a, int now) => a['a'] == 'bid' ? _bid(p, a, now) : super._act(p, a, now);

  String? _bid(int p, Map<dynamic, dynamic> a, int now) {
    final s = state, g = _guardTurn(p, a);
    if (g != null) return g;
    final round = s.info['bid'] ?? 0;
    if (round == 0 || s.info['hold'] != null) return 'wrongPhase';
    final up = s.pile.first.first.pip!.index, x = a['s'];
    s.players[p].timeouts = 0;
    if (x is int && x >= 0 && x < 4) {
      if (round == 1 ? x != up : x == up) return 'badSuit';
      _take(p, x, now);
      return null;
    }
    _emit(GameEvent('pass', player: p));
    final d = s.info['dealer']!;
    if (p != d) {
      _beginTurn((p + 1) % 4, now);
    } else if (round == 1) {
      s.info['bid'] = 2;
      _beginTurn((d + 1) % 4, now);
    } else {
      // Personne ne prend : on redistribue.
      _emit(GameEvent('redeal'));
      s.info['dealer'] = (d + 1) % 4;
      _nextDeal(now);
    }
    return null;
  }

  void _take(int p, int suit, int now) {
    final s = state, up = s.pile.first.first, d = s.info['dealer']!;
    s.pile = [];
    s.info
      ..['tr'] = suit
      ..['tk'] = p
      ..['bid'] = 0;
    s.players[p]
      ..hand.add(up)
      ..bump('takes');
    _emit(GameEvent('trump', player: p, n: suit, cards: [up]));
    for (var k = 1; k <= 4; k++) {
      final i = (d + k) % 4, got = <GameCard>[];
      for (var j = 0; j < (i == p ? 2 : 3); j++) {
        got.add(s.draw.removeLast());
      }
      s.players[i].hand.addAll(got);
      _emit(GameEvent('draw', player: i, n: got.length, private: got, privateTo: {i}));
    }
    for (var i = 0; i < 4; i++) {
      final h = s.players[i].hand;
      if (h.any((c) => c.pip!.index == suit && c.value == 13) && h.any((c) => c.pip!.index == suit && c.value == 12)) s.info['_bel'] = i;
    }
    _newTrick((d + 1) % 4, now);
  }

  @override
  void _onCard(int p, GameCard c) {
    final s = state;
    if (s.info['_bel'] == p && c.pip!.index == _trump && (c.value == 12 || c.value == 13)) {
      final n = (s.info['belN'] ?? 0) + 1;
      s.info['belN'] = n;
      _emit(GameEvent('event', player: p, key: n == 1 ? 'belote' : 'rebelote'));
      if (n == 2) s.players[p].bump('belotes');
    }
  }

  @override
  void _scoreTrick(int w, List<GameCard> t, bool last) {
    final s = state, team = w % 2;
    s.dealPts[team] += t.fold(0, (a, c) => a + belotePoints(c, _trump)) + (last ? 10 : 0);
    s.info['t$team'] = (s.info['t$team'] ?? 0) + 1;
  }

  @override
  void _endDeal(int now) {
    final s = state, tk = s.info['tk']!, tt = tk % 2, def = 1 - tt;
    final pts = List.of(s.dealPts), bel = [0, 0];
    for (final t in [0, 1]) {
      if (s.info['t$t'] == 8) pts[t] = 252;
    }
    final b = s.info['_bel'] ?? -1;
    if (b >= 0 && s.info['belN'] == 2) bel[b % 2] = 20;
    final made = pts[tt] + bel[tt] > pts[def] + bel[def];
    if (made) {
      s.scores[tt] += pts[tt] + bel[tt];
      s.scores[def] += pts[def] + bel[def];
      s.players[tk].bump('contracts');
    } else {
      s.scores[def] += (s.info['t$tt'] == 0 ? 252 : 162) + bel[def];
      s.scores[tt] += bel[tt];
    }
    if (s.info['t$tt'] == 8) s.players[tk].bump('capots');
    _emit(GameEvent('dealEnd', player: tk, n: made ? 1 : 0));
    if (s.scores.any((x) => x >= target)) {
      final win = s.scores[0] == s.scores[1] ? tt : (s.scores[0] > s.scores[1] ? 0 : 1);
      _rankBy((i) => (i % 2 == win ? 0 : 10) + (i == tk ? 0 : 1));
      return;
    }
    s.info['dealer'] = (s.info['dealer']! + 1) % 4;
    _hold(2, 2600, now);
  }

  @override
  void _finishByTime() {
    final s = state, sc = [s.scores[0] + s.dealPts[0], s.scores[1] + s.dealPts[1]];
    final win = sc[0] >= sc[1] ? 0 : 1;
    _rankBy((i) => i % 2 == win ? 0 : 1);
  }

  @override
  void _timeout(int now) {
    final s = state;
    if (s.info['hold'] == null && (s.info['bid'] ?? 0) > 0) {
      final p = s.current, missed = s.players[p].timeouts + 1;
      _emit(GameEvent('timeout', player: p));
      _bid(p, const {}, now);
      s.players[p].timeouts = missed;
      return;
    }
    super._timeout(now);
  }
}

// ---------------------------------------------------------------- Dame de pique

/// La Dame de pique : éviter les cœurs (1 point) et la dame de pique (13). Partie en 100.
class DameEngine extends TrickGame {
  DameEngine(super.state, super.rng);

  static const int target = 100;

  @override
  int _rankOf(GameCard c, int trump) => dameRank(c, trump);

  @override
  List<GameCard> _legal(int p) => dameLegal(state.players[p].hand, _trick, broken: state.info['hb'] == 1, first: state.info['first'] == 1);

  /// Sens du passage de cartes pour cette donne : +1 à gauche, −1 à droite, +2 en face, 0 aucun.
  int get _passDir {
    final n = state.players.length, d = state.info['deal'] ?? 1;
    if (n == 4) return const [0, 1, -1, 2][d % 4];
    return const [0, 1, -1][d % 3];
  }

  @override
  void _setup(List<int> prev, int now) {
    state
      ..scores = List.filled(state.players.length, 0)
      ..info['deal'] = 0;
    _nextDeal(now);
  }

  @override
  void _nextDeal(int now) {
    final s = state, n = s.players.length;
    s
      ..draw = (buildDeck(s.config)..shuffle(rng))
      ..discard = []
      ..dealPts = List.filled(n, 0);
    for (final p in s.players) {
      p.hand = [];
    }
    final pool = s.draw;
    s.draw = [];
    _dealAll(pool);
    s.info
      ..['deal'] = (s.info['deal'] ?? 0) + 1
      ..['hb'] = 0
      ..['first'] = 1
      ..remove('lead')
      ..remove('hold');
    _emptyFronts();
    final dir = _passDir;
    if (dir == 0) return _startPlay(now);
    s
      ..exchanges = [
        for (var i = 0; i < n; i++) [i, (i + dir + n) % n, 3],
      ]
      ..phase = Phase.exchange
      ..deadline = now + 30000;
    _emit(GameEvent('passCards', n: dir));
  }

  void _startPlay(int now) {
    final s = state;
    final lead = s.players.indexWhere((p) => p.hand.any((c) => c.pip == Pip.club && c.value == 2));
    _newTrick(lead < 0 ? 0 : lead, now);
  }

  @override
  String? _give(int p, Map<dynamic, dynamic> a, int now) {
    final s = state;
    if (s.phase != Phase.exchange) return 'wrongPhase';
    final i = s.exchanges.indexWhere((e) => e[0] == p);
    if (i < 0) return 'notYourTurn';
    final raw = a['c'];
    final cards = _pick(p, raw is String ? [raw] : raw);
    if (cards == null) return 'notInHand';
    if (cards.length != 3) return 'giveCount';
    s.players[p].timeouts = 0;
    _hand(i, cards, now);
    return null;
  }

  void _hand(int i, List<GameCard> cards, int now) {
    final s = state, e = s.exchanges.removeAt(i);
    s.players[e[0]].hand.removeWhere(cards.contains);
    s.fronts[e[0]] = cards;
    s.faceDown.addAll(cards.map((c) => c.id));
    _emit(GameEvent('give', player: e[0], n: 3));
    if (s.exchanges.isNotEmpty) return;
    final n = s.players.length, dir = _passDir;
    for (var k = 0; k < n; k++) {
      final to = (k + dir + n) % n, got = s.fronts[k];
      s.players[to].hand.addAll(got);
      _emit(GameEvent('tribute', player: k, target: to, n: got.length, private: got, privateTo: {k, to}));
    }
    s.phase = Phase.turn;
    _startPlay(now);
  }

  @override
  void _exchangeTimeout(int now) {
    final e = state.exchanges.first;
    final l = List.of(state.players[e[0]].hand)..sort((a, b) => (damePoints(b) * 20 + b.value).compareTo(damePoints(a) * 20 + a.value));
    _hand(0, l.take(3).toList(), now);
  }

  @override
  void _onCard(int p, GameCard c) {
    if (c.pip == Pip.heart && state.info['hb'] != 1) {
      state.info['hb'] = 1;
      _emit(GameEvent('event', player: p, key: 'hearts'));
    }
  }

  @override
  void _scoreTrick(int w, List<GameCard> t, bool last) {
    final s = state;
    s.dealPts[w] += t.fold(0, (a, c) => a + damePoints(c));
    s.info['first'] = 0;
    if (t.any((c) => c.pip == Pip.spade && c.value == 12)) {
      s.players[w].bump('queens');
      _emit(GameEvent('event', player: w, key: 'queen'));
    }
  }

  @override
  void _endDeal(int now) {
    final s = state, n = s.players.length, moon = s.dealPts.indexOf(26);
    for (var i = 0; i < n; i++) {
      s.scores[i] += moon < 0 ? s.dealPts[i] : (i == moon ? 0 : 26);
    }
    if (moon >= 0) {
      s.players[moon].bump('moons');
      _emit(GameEvent('event', player: moon, key: 'moon'));
    }
    for (var i = 0; i < n; i++) {
      if (s.dealPts[i] == 0) s.players[i].bump('clean');
    }
    _emit(GameEvent('dealEnd', n: moon));
    if (s.scores.any((x) => x >= target)) {
      _rankBy((i) => s.scores[i]);
      return;
    }
    _hold(2, 2600, now);
  }

  @override
  void _finishByTime() => _rankBy((i) => state.scores[i] + state.dealPts[i]);
}
